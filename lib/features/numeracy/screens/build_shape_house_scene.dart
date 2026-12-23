import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/shape_types.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_shape_piece.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';

const Color _kThemeColor = Color(0xFFAB7EC6);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'පූසාගේ මුහුණ හදමු! හැඩතල හරි තැන්වලට දාන්න.',
  ta: 'பூனையின் முகத்தை உருவாக்குவோம்! வடிவங்களை சரியான இடங்களில் வையுங்கள்.',
  en: "Let's build the cat's face! Put shapes in the right places.",
);
const _kGoodContinueText = LocalizedText(
  'හොඳයි! දිගටම මුහුණ හදමු!',
  ta: 'நன்று! முகத்தை தொடர்ந்து உருவாக்குவோம்!',
  en: "Good! Keep building the face!",
);
const _kSuccessText = LocalizedText(
  'පූසාගේ මුහුණ හැදුවා! ඉතාම ලස්සනයි!',
  ta: 'பூனையின் முகத்தை உருவாக்கினோம்! மிகவும் அழகு!',
  en: "You built the cat's face! Very beautiful!",
);
const _kTryAgainText = LocalizedText(
  'ආයෙ උත්සාහ කරමු. හරි තැනට දාන්න.',
  ta: 'மீண்டும் முயற்சிப்போம். சரியான இடத்தில் வையுங்கள்.',
  en: "Let's try again. Put in the right place.",
);
const _kHeaderText = LocalizedText(
  '🐱 පූසාගේ මුහුණ',
  ta: '🐱 பூனையின் முகம்',
  en: "🐱 Cat's Face",
);

// ─────────────────────────────────────────────────────────────────────────────
// Cat face geometry – everything expressed as fractions of faceW (W).
// Face height H = W (square canvas; the round head sits centred in it).
// ─────────────────────────────────────────────────────────────────────────────

// Head circle
const double _kHeadCX = 0.50; // fraction of W
const double _kHeadCY = 0.54; // fraction of H
const double _kHeadR = 0.38; // fraction of W

// Ears (triangles) – left and right, near the top of the head
const double _kEarW = 0.30; // fraction of W (each ear triangle width)
const double _kEarH = 0.30; // fraction of H (each ear triangle height)
const double _kEarLeftX = 0.06; // left edge of left ear
const double _kEarRightX = 0.64; // left edge of right ear
const double _kEarTopY = 0.02; // top of ears

// Eyes (squares) – placed above the nose, one per side
const double _kEyeSize = 0.16; // fraction of W
const double _kEyeLeftX = 0.22;
const double _kEyeRightX = 0.62;
const double _kEyeY = 0.42; // fraction of H

// Nose (circle) – centred, between the eyes
const double _kNoseCX = 0.50;
const double _kNoseCY = 0.58;
const double _kNoseR = 0.07;

// Mouth (rectangle) – centred below the nose
const double _kMouthW = 0.30;
const double _kMouthH = 0.10;
const double _kMouthX = 0.35; // left edge
const double _kMouthY = 0.70; // top edge

// Drop-zone detection – generous so small fingers hit reliably. Zones may
// overlap at this padding; that is harmless because each one only accepts its
// own shape, so the matching zone always wins the drop.
const double _kHitPad = 0.08;

// Placed-shape fill colours
const _kFill = {
  ShapeType.triangle: Color(0xFFFFA726), // orange ears
  ShapeType.square: Color(0xFF6D4C41), // brown eyes
  ShapeType.circle: Color(0xFFEF9A9A), // pink nose
  ShapeType.rectangle: Color(0xFF6D4C41), // brown mouth
};

// ─────────────────────────────────────────────────────────────────────────────

class BuildShapeHouseScene extends StatefulWidget {
  const BuildShapeHouseScene({super.key, this.onWrongAttempt});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" flag).
  final VoidCallback? onWrongAttempt;

  @override
  State<BuildShapeHouseScene> createState() => _BuildShapeHouseSceneState();
}

class _BuildShapeHouseSceneState extends State<BuildShapeHouseScene>
    with TickerProviderStateMixin {
  final Set<ShapeType> _placed = {};
  ShapeType? _hoveringZone; // which zone is the drag currently over
  late final ShapeAttempt _attempt;
  final GlobalKey _firstPieceKey = GlobalKey();
  final GlobalKey _firstTargetKey = GlobalKey();

  late final AnimationController _successCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;
  late final AnimationController _celebrationCtrl;

  bool _completed = false;
  bool _celebrating = false;
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  bool _introVoiceEnded = false;
  bool _voiceStarted = false;
  bool get _voiceActive => !_introVoiceEnded || MathDub.isQuizSpeaking.value;

  @override
  void initState() {
    super.initState();
    _attempt = ShapeAttempt(
      activityId: 'NUM_SHAPE_HOUSE_001',
      ageBand: '3-5',
      concept: 'shape_recognition',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _entranceCtrl.forward();
    });
    _playIntroThenQuiz();
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _playIntroThenQuiz() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.catShapeQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  void _onShapePlaced(ShapeType type) {
    _attempt.shapesPlaced++;
    GameSounds.correct();
    if (_placed.length + 1 == ShapeType.values.length) {
      MathDub.catShapeEnd();
    } else {
      MathDub.goodContinue();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
    }
    setState(() {
      _placed.add(type);
      _hoveringZone = null;
      _subtitle = _kGoodContinueText.current;
    });
    if (_placed.length == ShapeType.values.length) {
      _attempt.recordCompletion();
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() {
          _completed = true;
          _subtitle = _kSuccessText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
        _onComplete();
      });
    }
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    MathDub.tryAgain();
    widget.onWrongAttempt?.call();
    setState(() {
      _hoveringZone = null;
      _subtitle = _kTryAgainText.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/picnic-background.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              ignoring: _voiceActive,
              child: SafeArea(
                child: _portraitLayout(),
              ),
            ),
            if (_celebrating) _buildSuccessOverlay(),
            DragPathHint(
              fromKey: _firstPieceKey,
              toKey: _firstTargetKey,
              visible: _introVoiceEnded && !MathDub.isQuizSpeaking.value && _placed.isEmpty,
            ),
          ],
        ),
      ),
    );
  }

  // ── Portrait ───────────────────────────────────────────────────────────────

  Widget _portraitLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double h = constraints.maxHeight;
        final double mascotH = (h * 0.19).clamp(80.0, 120.0);
        final double shapesH = (h * 0.17).clamp(72.0, 105.0);
        const double vPad = 10;
        const double gap = 8;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            MathHeaderBar(
              title: _kHeaderText.current,
              accentColor: _kThemeColor,
              isDisabled: _voiceActive,
            ),
            const SizedBox(height: 8),
            const SizedBox(height: vPad),
            SizedBox(
              height: mascotH,
              child: MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
            ),
            const SizedBox(height: gap),
            Expanded(
              child: Center(
                child: mathGlassCard(
                  borderColor: _kThemeColor,
                  padding: const EdgeInsets.all(12),
                  onReplayVoice: () => MathDub.catShapeQuiz(),
                  // Size the square face from the space the card actually
                  // hands us. Guessing it from the screen height can overshoot
                  // (the header bar isn't in that sum), and the card clips —
                  // a clipped drop zone stops hit-testing, so shapes dropped
                  // on it would never land.
                  child: LayoutBuilder(
                    builder: (context, cardConstraints) {
                      final double side = math
                          .min(cardConstraints.maxWidth,
                              cardConstraints.maxHeight)
                          .clamp(100.0, 500.0);
                      return _buildCatFaceWidget(side);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: gap),
            SizedBox(
              height: shapesH,
              child: _buildPiecesRow(horizontal: true),
            ),
            const SizedBox(height: vPad),
          ],
        );
      },
    );
  }

  Widget _buildCatFaceWidget(double W) {
    final double H = W; // square canvas

    Widget buildTarget(
        ShapeType type, double left, double top, double width, double height,
        {Key? key}) {
      // Keep the zone inside the canvas: a Positioned that spills past the
      // Stack still paints (Clip.none) but never hit-tests, so padding placed
      // outside is dead space the child's finger can't use.
      final double l = left.clamp(0.0, W);
      final double t = top.clamp(0.0, H);
      final double r = (left + width).clamp(0.0, W);
      final double b = (top + height).clamp(0.0, H);
      return Positioned(
        left: l,
        top: t,
        width: r - l,
        height: b - t,
        child: DragTarget<ShapeType>(
          key: key,
          onWillAcceptWithDetails: (details) {
            if (details.data == type) {
              setState(() => _hoveringZone = type);
              return true;
            }
            return false;
          },
          onAcceptWithDetails: (details) {
            _onShapePlaced(details.data);
          },
          onLeave: (_) {
            if (_hoveringZone == type) {
              setState(() => _hoveringZone = null);
            }
          },
          builder: (_, __, ___) => const SizedBox.expand(),
        ),
      );
    }

    return SizedBox(
      width: W,
      height: H,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Static cat face drawing ───────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _CatFacePainter(W: W, H: H)),
          ),

          // ── Hover glow (repaints only when zone changes) ──────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _CatFaceGlowPainter(zone: _hoveringZone, W: W, H: H),
            ),
          ),

          // ── Filled shapes (appear when placed) ────────────────────────────
          if (_placed.contains(ShapeType.triangle)) ...[
            Positioned(
              left: W * _kEarLeftX,
              top: H * _kEarTopY,
              width: W * _kEarW,
              height: H * _kEarH,
              child: CustomPaint(
                painter: _EarPainter(
                    color: _kFill[ShapeType.triangle]!, flip: false),
              ),
            ),
            Positioned(
              left: W * _kEarRightX,
              top: H * _kEarTopY,
              width: W * _kEarW,
              height: H * _kEarH,
              child: CustomPaint(
                painter:
                    _EarPainter(color: _kFill[ShapeType.triangle]!, flip: true),
              ),
            ),
          ],

          if (_placed.contains(ShapeType.square)) ...[
            Positioned(
              left: W * _kEyeLeftX,
              top: H * _kEyeY,
              width: W * _kEyeSize,
              height: W * _kEyeSize,
              child: _eyeWidget(W * _kEyeSize),
            ),
            Positioned(
              left: W * _kEyeRightX,
              top: H * _kEyeY,
              width: W * _kEyeSize,
              height: W * _kEyeSize,
              child: _eyeWidget(W * _kEyeSize),
            ),
          ],

          if (_placed.contains(ShapeType.circle))
            Positioned(
              left: W * (_kNoseCX - _kNoseR),
              top: H * _kNoseCY - W * _kNoseR,
              width: W * _kNoseR * 2,
              height: W * _kNoseR * 2,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kFill[ShapeType.circle],
                ),
              ),
            ),

          if (_placed.contains(ShapeType.rectangle))
            Positioned(
              left: W * _kMouthX,
              top: H * _kMouthY,
              width: W * _kMouthW,
              height: H * _kMouthH,
              child: Container(
                decoration: BoxDecoration(
                  color: _kFill[ShapeType.rectangle],
                  borderRadius: BorderRadius.circular(H * _kMouthH * 0.3),
                ),
              ),
            ),

          // ── Individual Drag Targets ────────────────────────────────────────
          if (!_placed.contains(ShapeType.triangle))
            buildTarget(
                ShapeType.triangle,
                W * (_kEarLeftX - _kHitPad),
                H * (_kEarTopY - _kHitPad),
                W * (_kEarW * 2 + (_kEarRightX - _kEarLeftX - _kEarW)) +
                    W * _kHitPad * 2,
                H * (_kEarH + _kHitPad),
                key: _firstTargetKey),

          if (!_placed.contains(ShapeType.square))
            buildTarget(
                ShapeType.square,
                W * (_kEyeLeftX - _kHitPad),
                H * (_kEyeY - _kHitPad),
                W * (_kEyeRightX + _kEyeSize - _kEyeLeftX + _kHitPad * 2),
                W * (_kEyeSize + _kHitPad * 2)),

          if (!_placed.contains(ShapeType.circle))
            buildTarget(
                ShapeType.circle,
                W * (_kNoseCX - _kNoseR - _kHitPad),
                H * (_kNoseCY - _kHitPad) - W * _kNoseR,
                W * (_kNoseR * 2 + _kHitPad * 2),
                W * (_kNoseR * 2 + _kHitPad * 2)),

          if (!_placed.contains(ShapeType.rectangle))
            buildTarget(
                ShapeType.rectangle,
                W * (_kMouthX - _kHitPad),
                H * (_kMouthY - _kHitPad),
                W * (_kMouthW + _kHitPad * 2),
                H * (_kMouthH + _kHitPad * 2)),
        ],
      ),
    );
  }

  Widget _eyeWidget(double size) {
    return Container(
      decoration: BoxDecoration(
        color: _kFill[ShapeType.square],
        borderRadius: BorderRadius.circular(size * 0.18),
      ),
      child: Center(
        child: Container(
          width: size * 0.32,
          height: size * 0.32,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ── Draggable pieces row ───────────────────────────────────────────────────

  Widget _buildPiecesRow({required bool horizontal}) {
    final values = ShapeType.values;
    final pieces = List<Widget>.generate(values.length, (i) {
      final t = values[i];
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal ? 8 : 4,
          vertical: horizontal ? 0 : 4,
        ),
        child: ClipRect(
          child: SlideTransition(
            position: _entranceSlide,
            child: FadeTransition(
              opacity: _entranceFade,
              child: DraggableShapePiece(
                key: i == 0 ? _firstPieceKey : ValueKey(t),
                type: t,
                isPlaced: _placed.contains(t),
                onDragCanceled: _onDragCanceled,
              ),
            ),
          ),
        ),
      );
    });

    return horizontal
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: pieces,
          )
        : Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: pieces,
          );
  }

  void _onComplete() async {
    if (!_celebrating) {
      setState(() => _celebrating = true);
      _celebrationCtrl.forward(from: 0);
    }
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _celebrating = false);
    });

    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }

  void _showCompletionPopup() {
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
    Navigator.of(context).pop();
    setState(() {
      _placed.clear();
      _hoveringZone = null;
      _completed = false;
      _celebrating = false;
      _introVoiceEnded = false;
      _voiceStarted = false;
      _attempt.shapesPlaced = 0;
      _attempt.wrongDrops = 0;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _entranceCtrl.value = 0;
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _entranceCtrl.forward();
    });
    _playIntroThenQuiz();
  }

  // ── Success overlay ────────────────────────────────────────────────────────

  Widget _buildSuccessOverlay() {
    return Stack(
      children: [
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _celebrationCtrl,
            builder: (context, _) {
              final t = _celebrationCtrl.value;
              final opacity =
                  (t < 0.55 ? t / 0.55 : (1 - t) / 0.45).clamp(0.0, 1.0);
              return Opacity(
                opacity: opacity,
                child: const Stack(children: [
                  _Star(top: 0.10, left: 0.06, emoji: '⭐'),
                  _Star(top: 0.08, left: 0.76, emoji: '🌟'),
                  _Star(top: 0.18, left: 0.46, emoji: '✨'),
                  _Star(top: 0.28, left: 0.14, emoji: '⭐'),
                  _Star(top: 0.24, left: 0.68, emoji: '🌟'),
                  _Star(top: 0.38, left: 0.56, emoji: '✨'),
                  _Star(top: 0.44, left: 0.30, emoji: '⭐'),
                ]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cat face painter – draws the head outline and empty shape slots.
// All geometry constants are shared with the scene widget.
// ─────────────────────────────────────────────────────────────────────────────

class _CatFacePainter extends CustomPainter {
  final double W, H;
  const _CatFacePainter({required this.W, required this.H});

  @override
  void paint(Canvas canvas, Size size) {
    final headCenter = Offset(W * _kHeadCX, H * _kHeadCY);
    final headR = W * _kHeadR;

    // ── Drop shadow ──────────────────────────────────────────────────────────
    canvas.drawCircle(
      headCenter.translate(0, headR * 0.06),
      headR,
      Paint()
        ..color = Colors.black.withOpacity(0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..style = PaintingStyle.fill,
    );

    // ── Ear outlines (drawn behind the head) ────────────────────────────────
    final earOutline = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final earSlotFill = Paint()
      ..color = const Color(0xFFFFF9C4).withOpacity(0.70)
      ..style = PaintingStyle.fill;

    final leftEar = _earPath(left: true);
    final rightEar = _earPath(left: false);
    canvas.drawPath(leftEar, earSlotFill);
    canvas.drawPath(rightEar, earSlotFill);
    canvas.drawPath(leftEar, earOutline);
    canvas.drawPath(rightEar, earOutline);

    // ── Head (warm cream circle) ────────────────────────────────────────────
    canvas.drawCircle(
        headCenter, headR, Paint()..color = const Color(0xFFFFF8E1));
    canvas.drawCircle(
      headCenter,
      headR,
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // ── Eye slots (squares) ──────────────────────────────────────────────────
    final slotFill = Paint()
      ..color = const Color(0xFFFFF9C4).withOpacity(0.70)
      ..style = PaintingStyle.fill;
    final slotLine = Paint()
      ..color = const Color(0xFF757575)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final eyeX in [_kEyeLeftX, _kEyeRightX]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(W * eyeX, H * _kEyeY, W * _kEyeSize, W * _kEyeSize),
        Radius.circular(W * _kEyeSize * 0.18),
      );
      canvas.drawRRect(r, slotFill);
      canvas.drawRRect(r, slotLine);
    }

    // ── Nose slot (circle) ───────────────────────────────────────────────────
    canvas.drawCircle(
        Offset(W * _kNoseCX, H * _kNoseCY), W * _kNoseR, slotFill);
    canvas.drawCircle(
        Offset(W * _kNoseCX, H * _kNoseCY), W * _kNoseR, slotLine);

    // ── Mouth slot (rectangle) ───────────────────────────────────────────────
    final mouthRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(W * _kMouthX, H * _kMouthY, W * _kMouthW, H * _kMouthH),
      Radius.circular(H * _kMouthH * 0.3),
    );
    canvas.drawRRect(mouthRect, slotFill);
    canvas.drawRRect(mouthRect, slotLine);

    // ── Whiskers (decorative, always drawn) ─────────────────────────────────
    final whiskerPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final whiskerY = H * (_kMouthY + _kMouthH * 0.3);
    for (final dy in [-0.05, 0.0, 0.05]) {
      canvas.drawLine(
        Offset(W * 0.02, H * (whiskerY / H + dy)),
        Offset(W * 0.20, H * (whiskerY / H + dy * 0.6)),
        whiskerPaint,
      );
      canvas.drawLine(
        Offset(W * 0.98, H * (whiskerY / H + dy)),
        Offset(W * 0.80, H * (whiskerY / H + dy * 0.6)),
        whiskerPaint,
      );
    }

    // ── Rosy cheeks ───────────────────────────────────────────────────────────
    final blushPaint = Paint()
      ..color = const Color(0xFFFFCDD2).withOpacity(0.65);
    canvas.drawCircle(Offset(W * 0.16, H * 0.64), W * 0.045, blushPaint);
    canvas.drawCircle(Offset(W * 0.84, H * 0.64), W * 0.045, blushPaint);
  }

  Path _earPath({required bool left}) {
    final baseX = left ? _kEarLeftX : _kEarRightX;
    if (left) {
      return Path()
        ..moveTo(W * baseX, H * (_kEarTopY + _kEarH))
        ..lineTo(W * baseX, H * _kEarTopY)
        ..lineTo(W * (baseX + _kEarW), H * (_kEarTopY + _kEarH))
        ..close();
    }
    return Path()
      ..moveTo(W * (baseX + _kEarW), H * (_kEarTopY + _kEarH))
      ..lineTo(W * (baseX + _kEarW), H * _kEarTopY)
      ..lineTo(W * baseX, H * (_kEarTopY + _kEarH))
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Glow painter – highlights the currently hovered zone in gold.
// ─────────────────────────────────────────────────────────────────────────────

class _CatFaceGlowPainter extends CustomPainter {
  final ShapeType? zone;
  final double W, H;

  const _CatFaceGlowPainter(
      {required this.zone, required this.W, required this.H});

  static const _glowColor = Color(0xFFFFD700);

  @override
  void paint(Canvas canvas, Size size) {
    if (zone == null) return;

    final fill = Paint()
      ..color = _glowColor.withOpacity(0.28)
      ..style = PaintingStyle.fill;

    final stroke = Paint()
      ..color = _glowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    switch (zone!) {
      case ShapeType.triangle:
        for (final left in [true, false]) {
          final path = _earPath(left: left);
          canvas.drawPath(path, fill);
          canvas.drawPath(path, stroke);
        }

      case ShapeType.square:
        for (final eyeX in [_kEyeLeftX, _kEyeRightX]) {
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(W * eyeX, H * _kEyeY, W * _kEyeSize, W * _kEyeSize),
            Radius.circular(W * _kEyeSize * 0.18),
          );
          canvas.drawRRect(r, fill);
          canvas.drawRRect(r, stroke);
        }

      case ShapeType.circle:
        canvas.drawCircle(
            Offset(W * _kNoseCX, H * _kNoseCY), W * _kNoseR, fill);
        canvas.drawCircle(
            Offset(W * _kNoseCX, H * _kNoseCY), W * _kNoseR, stroke);

      case ShapeType.rectangle:
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(W * _kMouthX, H * _kMouthY, W * _kMouthW, H * _kMouthH),
          Radius.circular(H * _kMouthH * 0.3),
        );
        canvas.drawRRect(r, fill);
        canvas.drawRRect(r, stroke);
    }
  }

  Path _earPath({required bool left}) {
    final baseX = left ? _kEarLeftX : _kEarRightX;
    if (left) {
      return Path()
        ..moveTo(W * baseX, H * (_kEarTopY + _kEarH))
        ..lineTo(W * baseX, H * _kEarTopY)
        ..lineTo(W * (baseX + _kEarW), H * (_kEarTopY + _kEarH))
        ..close();
    }
    return Path()
      ..moveTo(W * (baseX + _kEarW), H * (_kEarTopY + _kEarH))
      ..lineTo(W * (baseX + _kEarW), H * _kEarTopY)
      ..lineTo(W * baseX, H * (_kEarTopY + _kEarH))
      ..close();
  }

  @override
  bool shouldRepaint(covariant _CatFaceGlowPainter old) => old.zone != zone;
}

// ─────────────────────────────────────────────────────────────────────────────
// Ear painter (filled triangle, mirrored for the right ear)
// ─────────────────────────────────────────────────────────────────────────────

class _EarPainter extends CustomPainter {
  final Color color;
  final bool flip;
  const _EarPainter({required this.color, required this.flip});

  @override
  void paint(Canvas canvas, Size size) {
    final path = flip
        ? (Path()
          ..moveTo(size.width, size.height)
          ..lineTo(size.width, 0)
          ..lineTo(0, size.height)
          ..close())
        : (Path()
          ..moveTo(0, size.height)
          ..lineTo(0, 0)
          ..lineTo(size.width, size.height)
          ..close());

    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Star particle (success overlay)
// ─────────────────────────────────────────────────────────────────────────────

class _Star extends StatelessWidget {
  const _Star({required this.top, required this.left, required this.emoji});
  final double top, left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.of(context).size;
    return Positioned(
      top: s.height * top,
      left: s.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
