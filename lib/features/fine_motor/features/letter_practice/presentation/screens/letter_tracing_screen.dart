import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

import '../../data/models/sinhala_letter_model.dart';
import '../painters/letter_tracing_painter.dart';
import '../utils/letter_tracing_geometry.dart';
import '../../../../core/localization/app_localizer.dart';
import '../../../../domain/entities/enums.dart';
import '../../../../presentation/widgets/app_background.dart';
import '../../../../presentation/widgets/blinking_button.dart';

/// Phases of the guided experience.
enum _TracePhase { demo, ready, tracing, success }

/// Full-screen guided letter writing page.
///
/// Flow:
/// 1. When the page opens it automatically animates the writing path so the
///    child sees *how* the letter is formed (the "demo").
/// 2. After the demo the child traces the letter on top of the guide.
/// 3. Whenever the finger strays off the path or moves backwards/reverse, the
///    phone vibrates until the child gets back onto the correct path.
class LetterTracingScreen extends StatefulWidget {
  const LetterTracingScreen({super.key, required this.letter});

  final SinhalaLetterModel letter;

  @override
  State<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends State<LetterTracingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _demoController;

  LetterTracingGeometry? _geometry;
  double _geometryBoardSize = 0;

  _TracePhase _phase = _TracePhase.demo;

  // Live trace state.
  List<Offset> _errorPoints = <Offset>[];
  double _tracedDistance = 0;

  // Vibration bookkeeping.
  bool _isVibrating = false;
  bool _hasVibrator = false;

  @override
  void initState() {
    super.initState();
    _demoController = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _phase = _TracePhase.ready);
        }
      });
    _initVibrator();
  }

  Future<void> _initVibrator() async {
    try {
      _hasVibrator = await Vibration.hasVibrator() ?? false;
    } catch (_) {
      _hasVibrator = false;
    }
  }

  @override
  void dispose() {
    _stopVibration();
    _demoController.dispose();
    super.dispose();
  }

  // ── Geometry / demo ───────────────────────────────────────────────────────

  LetterTracingGeometry _ensureGeometry(double boardSize) {
    final existing = _geometry;
    if (existing != null && _geometryBoardSize == boardSize) {
      return existing;
    }

    final geometry = LetterTracingGeometry.build(
      letter: widget.letter,
      boardSize: boardSize,
    );
    _geometry = geometry;
    _geometryBoardSize = boardSize;

    // Configure and start the demo once we know the real board size.
    // A gentler pace (longer per board length) makes the stroke easy for a
    // young child to follow.
    final durationMs = (geometry.totalLength * 11).clamp(3000, 8000).toInt();
    _demoController.duration = Duration(milliseconds: durationMs);
    if (!geometry.isEmpty && _phase == _TracePhase.demo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _phase == _TracePhase.demo) {
          _demoController.forward(from: 0);
        }
      });
    }
    return geometry;
  }

  void _replayDemo() {
    _stopVibration();
    setState(() {
      _phase = _TracePhase.demo;
      _errorPoints = const [];
      _tracedDistance = 0;
    });
    _demoController.forward(from: 0);
  }

  void _restartTracing() {
    _stopVibration();
    setState(() {
      _phase = _TracePhase.ready;
      _errorPoints = const [];
      _tracedDistance = 0;
    });
  }

  // ── Vibration ─────────────────────────────────────────────────────────────

  void _startVibration() {
    if (_isVibrating || !_hasVibrator) {
      return;
    }
    _isVibrating = true;
    try {
      // repeat: 0 loops the pattern from the start until cancelled, giving a
      // continuous buzz while the child stays on the wrong path.
      Vibration.vibrate(pattern: const [0, 300, 120, 300], repeat: 0);
    } catch (_) {
      _isVibrating = false;
    }
  }

  void _stopVibration() {
    if (!_isVibrating) {
      return;
    }
    _isVibrating = false;
    try {
      Vibration.cancel();
    } catch (_) {
      // Ignore platform errors on cancel.
    }
  }

  // ── Tracing gestures ──────────────────────────────────────────────────────

  bool get _canTrace =>
      _phase == _TracePhase.ready || _phase == _TracePhase.tracing;

  void _handlePanStart(DragStartDetails details) {
    if (!_canTrace) {
      return;
    }
    setState(() {
      _phase = _TracePhase.tracing;
      _errorPoints = const [];
    });
    _evaluatePoint(details.localPosition);
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (!_canTrace) {
      return;
    }
    _evaluatePoint(details.localPosition);
  }

  void _handlePanEnd(DragEndDetails details) {
    _stopVibration();
    setState(() => _errorPoints = const []);
  }

  /// Core validation: compares the touch against the nearest path sample and
  /// decides whether it is on-path, off-path, or moving in reverse.
  void _evaluatePoint(Offset point) {
    final geometry = _geometry;
    if (geometry == null || geometry.isEmpty) {
      return;
    }

    final onPathTolerance = geometry.boardSize * 0.11;
    final reverseSlack = geometry.boardSize * 0.06;
    // How far ahead (in arc-length) the touch is allowed to match. Keeping this
    // small forces the trace to advance continuously and prevents it from
    // snapping onto a later, overlapping part of the path that loops back near
    // the finger — the cause of auto-filling and ending early.
    final forwardWindow = geometry.boardSize * 0.33;

    // Search only the slice of the path around the current progress.
    final nearest = geometry.nearestSampleInRange(
      point,
      from: _tracedDistance - reverseSlack,
      to: _tracedDistance + forwardWindow,
    );

    final offPath = nearest == null || nearest.distance > onPathTolerance;

    if (offPath) {
      _startVibration();
      setState(() {
        _errorPoints = [..._errorPoints, point];
        if (_errorPoints.length > 24) {
          _errorPoints = _errorPoints.sublist(_errorPoints.length - 24);
        }
      });
      return;
    }

    // Back on the right track.
    _stopVibration();
    setState(() {
      _errorPoints = const [];
      _tracedDistance = math.max(_tracedDistance, nearest.sample.distance);
    });

    // Require the trace to reach essentially the end of the path. A lower
    // threshold let the final tail/loop of the letter be skipped while still
    // celebrating "Well done", so keep this close to 1.0.
    if (_tracedDistance >= geometry.totalLength * 0.985 &&
        _phase != _TracePhase.success) {
      _completeTracing();
    }
  }

  void _completeTracing() {
    _stopVibration();
    if (_hasVibrator) {
      try {
        // A friendly double-buzz to celebrate success.
        Vibration.vibrate(pattern: const [0, 80, 60, 80]);
      } catch (_) {}
    }
    setState(() => _phase = _TracePhase.success);
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: widget.letter.hasStrokePaths
                ? _buildContent()
                : Column(
                    children: [
                      _buildBackButton(),
                      Expanded(
                        child: Center(
                          child: Text(
                            switch (AppLocalizer.currentLanguage) {
                              AppLanguage.tamil => 'இந்த எழுத்துக்கான வழிகாட்டி விரைவில் வரும்.',
                              AppLanguage.english => 'A guide for this letter will come soon.',
                              AppLanguage.sinhala => 'මෙම අකුරට මාර්ගෝපදේශය ඉදිරියේදී එයි.',
                            },
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 16),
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

  Widget _buildContent() {
    return Column(
      children: [
        _buildBackButton(),
        Expanded(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boardSize = math.max(
                  160.0,
                  math.min(constraints.maxWidth, constraints.maxHeight),
                );
                final geometry = _ensureGeometry(boardSize);

                return SizedBox(
                  width: boardSize,
                  height: boardSize,
                  child: _buildBoard(geometry, boardSize),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildControls(),
      ],
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: BlinkingButton(
        child: Material(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.of(context).maybePop(),
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final lang = AppLocalizer.currentLanguage;
    final (title, subtitle) = switch ((_phase, lang)) {
      (_TracePhase.demo, AppLanguage.tamil) => ('பார் — எப்படி எழுதுவது', 'நகரும் புள்ளியை எழுத்து வழியாக பின்பற்று.'),
      (_TracePhase.demo, AppLanguage.english) => ('Watch — how to write', 'Follow the moving dot along the letter.'),
      (_TracePhase.demo, AppLanguage.sinhala) => ('බලන්න — ලියන විදිහ', 'අකුර දිගේ ගමන් කරන තිත අනුගමනය කරන්න.'),
      (_TracePhase.ready, AppLanguage.tamil) => ('இப்போது நீ முயற்சி செய்!', 'தொடக்கத்திலிருந்து விரலால் எழுத்தை தடவு.'),
      (_TracePhase.ready, AppLanguage.english) => ('Now you try!', 'Trace the letter with your finger from the start.'),
      (_TracePhase.ready, AppLanguage.sinhala) => ('දැන් ඔයා උත්සාහ කරන්න!', 'ආරම්භයේ සිට ඇඟිල්ලෙන් අකුර ලියන්න.'),
      (_TracePhase.tracing, AppLanguage.tamil) => ('நன்றாக செய்கிறாய்!', 'கோட்டில் இரு — தவறான பாதையில் போனால் அதிரும்.'),
      (_TracePhase.tracing, AppLanguage.english) => ('Good work! Keep going', 'Stay on the line — the phone vibrates if you move away.'),
      (_TracePhase.tracing, AppLanguage.sinhala) => ('හොඳයි! ඉදිරියට යමු', 'රේඛාව මතම යන්න — වැරදි මගට ගියොත් phone එක vibrate වෙයි.'),
      (_TracePhase.success, AppLanguage.tamil) => ('அருமை! முடிந்தது 🎉', '${widget.letter.displayName.l10n} சரியாக எழுதினாய்.'),
      (_TracePhase.success, AppLanguage.english) => ('Great! You traced it 🎉', 'You traced ${widget.letter.displayName.l10n} correctly.'),
      (_TracePhase.success, AppLanguage.sinhala) => ('සුපිරි! හරියට ලිව්වා 🎉', '${widget.letter.displayName.l10n} හරියට ලිව්වා.'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
        ),
      ],
    );
  }

  Widget _buildBoard(LetterTracingGeometry geometry, double boardSize) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: _handlePanStart,
          onPanUpdate: _handlePanUpdate,
          onPanEnd: _handlePanEnd,
          child: AnimatedBuilder(
            animation: _demoController,
            builder: (context, _) {
              final demoDistance = _phase == _TracePhase.demo
                  ? geometry.totalLength * _demoController.value
                  : 0.0;
              return CustomPaint(
                painter: LetterTracingPainter(
                  geometry: geometry,
                  demoDistance: demoDistance,
                  tracedDistance: _tracedDistance,
                  errorPoints: _errorPoints,
                  showDemoPen: _phase == _TracePhase.demo,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Expanded(
          child: BlinkingButton(
            enabled: _phase != _TracePhase.demo,
            child: OutlinedButton.icon(
              onPressed: _phase == _TracePhase.demo ? null : _replayDemo,
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: Text('නැවත බලමු'.l10n),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BlinkingButton(
            enabled: _phase != _TracePhase.demo,
            child: FilledButton.icon(
              onPressed: _phase == _TracePhase.demo ? null : _restartTracing,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('නැවත උත්සාහ කරන්න'.l10n),
            ),
          ),
        ),
      ],
    );
  }
}

