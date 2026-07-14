import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/shape_types.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_shape_piece.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/shape_drop_outline.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_dub.dart';
import '../widgets/math_theme.dart';
import '../../../core/widgets/tap_hint_arrow.dart';

const Color _kThemeColor = Color(0xFFF5A623);

const _kInstructionText = LocalizedText(
  'හැඩ හරි තැනට ගැළෙමු.',
  ta: 'வடிவங்களை சரியான இடத்தில் பொருத்துவோம்.',
  en: "Let's match shapes in the right place.",
);
const _kCorrectText = LocalizedText(
  'හොඳයි! දිගටම ගැළෙමු!',
  ta: 'நன்று! தொடர்ந்து பொருத்துவோம்!',
  en: 'Good! Keep matching!',
);
const _kCompletedText = LocalizedText(
  'හරිම හොඳයි! හැඩ හතරම හරි තැනට ගැලපුවා.',
  ta: 'மிகவும் நன்று! நான்கு வடிவங்களையும் சரியான இடத்தில் பொருத்தினீர்கள்.',
  en: 'Very good! All four shapes matched correctly.',
);
const _kWrongText = LocalizedText(
  'තව වරක් උත්සාහ කරමු. එකම හැඩය හොයාගමු.',
  ta: 'மீண்டும் முயற்சிப்போம். அதே வடிவத்தைக் கண்டுபிடிப்போம்.',
  en: "Let's try again. Find the same shape.",
);
const _kHeaderTitle = LocalizedText(
  '🧩 හැඩ ගැලපෙමු',
  ta: '🧩 வடிவங்களைப் பொருத்துவோம்',
  en: '🧩 Match Shapes',
);

class ShapePuzzleScene extends StatefulWidget {
  const ShapePuzzleScene({super.key});

  @override
  State<ShapePuzzleScene> createState() => _ShapePuzzleSceneState();
}

class _ShapePuzzleSceneState extends State<ShapePuzzleScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final Set<ShapeType> _matched = {};
  final GlobalKey _firstPieceKey = GlobalKey();
  final GlobalKey _firstOutlineKey = GlobalKey();

  late final ShapeAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;

  bool _completed = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = ShapeAttempt(
      activityId: 'NUM_SHAPE_PUZZLE_001',
      ageBand: '3-4',
      concept: 'shape_matching',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 480));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  void _onShapeMatched(ShapeType type) {
    _attempt.shapesPlaced++;
    GameSounds.correct();
    setState(() {
      _matched.add(type);
      _subtitle = _kCorrectText.current;
    });
    if (_matched.length == ShapeType.values.length) {
      _attempt.recordCompletion();
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() {
          _completed = true;
          _subtitle = _kCompletedText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
        _autoShowCompletion();
      });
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
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _matched.clear();
      _completed = false;
      
      _attempt.shapesPlaced = 0;
      _attempt.wrongDrops = 0;
      _attempt.attempts = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _entranceCtrl.value = 0;
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  void _onWrongDrop() {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    setState(() {
      _subtitle = _kWrongText.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
  }

  @override
  
  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _autoShowCompletion() async {
    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg2.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: _portraitLayout(),
            )),
            if (_completed) _buildSuccessOverlay(),
            
            DragPathHint(
              fromKey: _firstPieceKey,
              toKey: _firstOutlineKey,
              visible: _introVoiceEnded && !MathDub.isQuizSpeaking.value && _matched.isEmpty,
            ),
          ],
        ),
      ),
    );
  }

  // ── Portrait ────────────────────────────────────────────────────────────────

  Widget _portraitLayout() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final double h = constraints.maxHeight;
        final double w = constraints.maxWidth;
        final double mascotH = (h * 0.14).clamp(56.0, 86.0);
        final double piecesH = (h * 0.16).clamp(68.0, 100.0);
        const double vPad = 10, gap = 8;
        final double gridH = h - vPad * 2 - mascotH - gap * 2 - piecesH;
        final double cellSize = ((gridH - 12) / 2).clamp(60.0, 180.0);
        final double clampedCell = ((w - 44) / 2).clamp(60.0, cellSize);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            MathHeaderBar(isDisabled: (!_introVoiceEnded || MathDub.isQuizSpeaking.value) || _completed,
              title: _kHeaderTitle.current,
              accentColor: _kThemeColor,
            ),
            const SizedBox(height: 8),
            const SizedBox(height: vPad),
            MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
            const SizedBox(height: gap),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: mathGlassCard(
                    borderColor: _kThemeColor,
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 12),
                    onReplayVoice: () => MathDub.sortByShapeQuiz(),
                    child: _buildOutlinesGrid(clampedCell),
                  ),
                ),
              ),
            ),
            const SizedBox(height: gap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: mathGlassCard(
                borderColor: _kThemeColor,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: SizedBox(height: piecesH, child: _buildPiecesRow()),
              ),
            ),
            const SizedBox(height: vPad),
          ],
        );
      },
    );
  }

  Widget _buildOutlinesGrid(double cellSize) {
    final types = ShapeType.values;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShapeDropOutline(
              key: _firstOutlineKey,
              shapeType: types[0],
              isMatched: _matched.contains(types[0]),
              onAccept: () => _onShapeMatched(types[0]),
              size: cellSize,
            ),
            const SizedBox(width: 12),
            ShapeDropOutline(
              shapeType: types[1],
              isMatched: _matched.contains(types[1]),
              onAccept: () => _onShapeMatched(types[1]),
              size: cellSize,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShapeDropOutline(
              shapeType: types[2],
              isMatched: _matched.contains(types[2]),
              onAccept: () => _onShapeMatched(types[2]),
              size: cellSize,
            ),
            const SizedBox(width: 12),
            ShapeDropOutline(
              shapeType: types[3],
              isMatched: _matched.contains(types[3]),
              onAccept: () => _onShapeMatched(types[3]),
              size: cellSize,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPiecesRow({bool wrap = false}) {
    final values = ShapeType.values;
    final pieces = List<Widget>.generate(values.length, (i) {
      final t = values[i];
      return ClipRect(
        child: SlideTransition(
          position: _entranceSlide,
          child: FadeTransition(
            opacity: _entranceFade,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: DraggableShapePiece(
                key: i == 0 ? _firstPieceKey : ValueKey(t),
                type: t,
                isPlaced: _matched.contains(t),
                onDragCanceled: _onWrongDrop,
              ),
            ),
          ),
        ),
      );
    });

    if (wrap) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: pieces,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: pieces,
    );
  }

  // ── Success overlay ─────────────────────────────────────────────────────────

  Widget _buildSuccessOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _successCtrl,
        builder: (_, __) {
          final t = _successCtrl.value;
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
    );
  }
}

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
