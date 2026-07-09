import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../assets/asset_preload_store.dart';
import '../assets/asset_preloader.dart';
import '../localization/localized_text.dart';

const _kTitle = LocalizedText(
  'සියල්ල සූදානම් කරමින්',
  ta: 'எல்லாம் தயாராகிறது',
  en: 'Getting everything ready',
);

const _kSubtitle = LocalizedText(
  'මෙය සිදුවන්නේ එක් වරක් පමණි',
  ta: 'இது ஒரு முறை மட்டுமே நடக்கும்',
  en: 'This happens only once',
);

const _kMessages = [
  LocalizedText(
    'සියලු සෙල්ලම් බාගත වෙමින්...',
    ta: 'எல்லா விளையாட்டுகளும் பதிவிறக்கம்...',
    en: 'Downloading all the fun...',
  ),
  LocalizedText(
    'පින්තූර සහ හඬ රැගෙන එමින්...',
    ta: 'படங்களும் ஒலிகளும் வருகின்றன...',
    en: 'Gathering pictures and sounds...',
  ),
  LocalizedText(
    'තව ටිකයි, ලෑස්තියි!',
    ta: 'இன்னும் கொஞ்சம்!',
    en: 'Almost ready!',
  ),
  // LocalizedText(
  //   'ඔබට අන්තර්ජාලය නැතුවත් සෙල්ලම් කළ හැකි වේවි 🎉',
  //   ta: 'இணையம் இல்லாமலும் விளையாடலாம் 🎉',
  //   en: 'So you can play even offline 🎉',
  // ),
];

const _kReadyMessage = LocalizedText('සූදානම්!', ta: 'தயார்!', en: 'All set!');

const _kOfflineMessage = LocalizedText(
  'අපොයි! අන්තර්ජාලය පරීක්ෂා කර නැවත උත්සාහ කරන්න.',
  ta: 'அச்சச்சோ! இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
  en: 'Oops! Check your internet and try again.',
);

const _kRetryLabel = LocalizedText(
  'නැවත උත්සාහ කරන්න',
  ta: 'மீண்டும் முயற்சி',
  en: 'Try again',
);

/// Full-screen, one-time gate that downloads **every** remote asset the app
/// uses (the `all` preload manifest) into the shared cache with a playful
/// animated percentage, then calls [onDone].
///
/// Shown by `AuthGate` right after a parent registers or first signs in on a
/// device (gated by [AssetPreloadStore]). Unlike `FeatureLoadingScreen` it does
/// not build a child in place — it hands control back to the caller via
/// [onDone] once the whole-app download finishes (or is safely skipped).
///
/// Failure handling mirrors the feature gate so a child is never locked out:
///   * manifest missing (not uploaded yet / offline first run) → skip to
///     [onDone] **without** marking done, so a later launch can still download;
///   * partial failure → mark done and continue (the rest streams on demand);
///   * total failure (no connectivity, nothing cached) → retry screen.
class InitialAssetDownloadScreen extends StatefulWidget {
  const InitialAssetDownloadScreen({
    super.key,
    required this.onDone,
    this.manifestKey = 'all',
    this.mascot = '🚀',
    this.gradientColors = const [Color(0xFF8FD9F5), Color(0xFFFFF4C2)],
  });

  /// Called once when the app is ready to enter (download complete, skipped, or
  /// partially complete). Never called on a total failure — the user retries.
  final VoidCallback onDone;

  /// CDN manifest key to download; `all` = the whole-app manifest.
  final String manifestKey;

  /// Emoji riding the progress ring while downloading.
  final String mascot;

  /// Background gradient (top → bottom).
  final List<Color> gradientColors;

  @override
  State<InitialAssetDownloadScreen> createState() =>
      _InitialAssetDownloadScreenState();
}

class _InitialAssetDownloadScreenState extends State<InitialAssetDownloadScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bobCtrl;
  late final AnimationController _driftCtrl;
  Timer? _messageTimer;

  var _fraction = 0.0;
  var _completedFiles = 0;
  var _totalFiles = 0;
  var _messageIndex = 0;
  var _failed = false;
  var _done = false;

  @override
  void initState() {
    super.initState();
    _bobCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _driftCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _messageTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted && !_done && !_failed) {
        setState(() => _messageIndex = (_messageIndex + 1) % _kMessages.length);
      }
    });
    _start();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _bobCtrl.dispose();
    _driftCtrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _failed = false;
      _fraction = 0;
      _completedFiles = 0;
      _totalFiles = 0;
    });

    List<String> paths;
    try {
      paths = await AssetPreloader.loadManifest(widget.manifestKey);
    } catch (_) {
      // No whole-app manifest available yet (not uploaded, or offline on a
      // brand-new device): don't lock the child out. Enter WITHOUT marking
      // done so a later launch — once the manifest exists — still downloads.
      if (mounted) widget.onDone();
      return;
    }
    if (!mounted) return;

    final result = await AssetPreloader.preload(
      paths,
      isCancelled: () => !mounted,
      onProgress: (p) {
        if (!mounted) return;
        setState(() {
          _fraction = p.fraction;
          _completedFiles = p.completedFiles;
          _totalFiles = p.totalFiles;
        });
      },
    );
    if (!mounted) return;

    if (result.isTotalFailure) {
      setState(() => _failed = true);
      return;
    }

    // Success or partial success: persist so we skip this gate from now on and
    // can re-index the cache offline on future launches.
    await AssetPreloadStore.saveManifest(paths);
    await AssetPreloadStore.markDone();
    if (!mounted) return;

    // Hold on a celebratory "All set!" beat so the jump to home doesn't flash.
    setState(() {
      _fraction = 1;
      _done = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.gradientColors,
          ),
        ),
        child: Stack(
          children: [
            // Drifting playful background.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _driftCtrl,
                builder: (context, _) => CustomPaint(
                  painter: _DriftingBubblesPainter(progress: _driftCtrl.value),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: _failed
                      ? _buildRetry(context)
                      : _buildProgress(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(BuildContext context) {
    final percent = (_fraction * 100).clamp(0, 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _kTitle.of(context),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF335066),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _kSubtitle.of(context),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF335066).withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 36),
        _RingMascot(
          bob: _bobCtrl,
          fraction: _fraction,
          mascot: _done ? '🎉' : widget.mascot,
        ),
        const SizedBox(height: 20),
        Text(
          '$percent%',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Color(0xFF335066),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _done
                ? _kReadyMessage.of(context)
                : _kMessages[_messageIndex].of(context),
            key: ValueKey(_done ? 'done' : _messageIndex),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF335066),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _StarProgressBar(fraction: _fraction),
        if (_totalFiles > 0) ...[
          const SizedBox(height: 12),
          Text(
            '$_completedFiles / $_totalFiles',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF335066).withValues(alpha: 0.65),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRetry(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('😢', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 20),
        Text(
          _kOfflineMessage.of(context),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF335066),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _start,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF8A3D),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: Text(
            _kRetryLabel.of(context),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

/// Mascot bobbing inside a soft white disc, wrapped by a circular progress ring
/// whose leading edge carries a star.
class _RingMascot extends StatelessWidget {
  const _RingMascot({
    required this.bob,
    required this.fraction,
    required this.mascot,
  });

  final AnimationController bob;
  final double fraction;
  final String mascot;

  @override
  Widget build(BuildContext context) {
    const size = 168.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: fraction.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(fraction: value),
            child: child,
          ),
        );
      },
      child: Center(
        child: AnimatedBuilder(
          animation: bob,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(bob.value);
            return Transform.translate(
              offset: Offset(0, -10 * t),
              child: Transform.rotate(angle: (t - 0.5) * 0.14, child: child),
            );
          },
          child: Container(
            width: 118,
            height: 118,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Text(mascot, style: const TextStyle(fontSize: 58)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction});

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawCircle(center, radius, track);

    if (fraction > 0) {
      final fill = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF8A3D)],
        ).createShader(rect);
      const start = -math.pi / 2;
      final sweep = 2 * math.pi * fraction.clamp(0.0, 1.0);
      canvas.drawArc(rect, start, sweep, false, fill);

      // Star riding the leading edge of the fill.
      final angle = start + sweep;
      final starOffset = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final tp = TextPainter(
        text: const TextSpan(text: '⭐', style: TextStyle(fontSize: 26)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, starOffset - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

/// Chunky rounded progress bar with a star riding the fill edge.
class _StarProgressBar extends StatelessWidget {
  const _StarProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: fraction.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SizedBox(
              height: 36,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    top: 6,
                    bottom: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 6,
                    bottom: 6,
                    width: width * value,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB74D), Color(0xFFFF8A3D)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (width * value - 14).clamp(0.0, width - 28),
                    top: 0,
                    child: const Text('⭐', style: TextStyle(fontSize: 26)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Soft translucent bubbles drifting upward behind the loader — cheap, endless,
/// and calming while a large download runs.
class _DriftingBubblesPainter extends CustomPainter {
  _DriftingBubblesPainter({required this.progress});

  /// 0 → 1 loop value from the drift controller.
  final double progress;

  // Fixed pseudo-random layout so bubbles keep their identity across frames.
  static const _seeds = [
    [0.12, 22.0, 0.0],
    [0.28, 14.0, 0.55],
    [0.45, 30.0, 0.2],
    [0.62, 16.0, 0.8],
    [0.74, 24.0, 0.35],
    [0.88, 12.0, 0.65],
    [0.20, 18.0, 0.9],
    [0.55, 20.0, 0.1],
    [0.82, 28.0, 0.45],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (final s in _seeds) {
      final x = s[0] * size.width;
      final r = s[1];
      final phase = (progress + s[2]) % 1.0;
      // Rise from just below the bottom to just above the top.
      final y = size.height * (1.1 - 1.2 * phase);
      final wobble = math.sin((phase + s[2]) * 2 * math.pi) * 10;
      canvas.drawCircle(Offset(x + wobble, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_DriftingBubblesPainter old) => old.progress != progress;
}
