import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/sinhala_letter_model.dart';
import '../../data/services/letter_loader_service.dart';
import '../painters/letter_practice_painter.dart';
import '../widgets/letter_selector_widget.dart';
import 'letter_tracing_screen.dart';

class LetterPracticeScreen extends StatefulWidget {
  const LetterPracticeScreen({
    super.key,
    this.initialLetterId,
    this.preloadedLetters = const [],
  });

  final String? initialLetterId;
  final List<SinhalaLetterModel> preloadedLetters;

  @override
  State<LetterPracticeScreen> createState() => _LetterPracticeScreenState();
}

class _LetterPracticeScreenState extends State<LetterPracticeScreen> {
  final LetterLoaderService _letterLoaderService = const LetterLoaderService();

  List<SinhalaLetterModel> _letters = const [];
  List<Offset?> _tracePoints = <Offset?>[];
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedIndex = 0;
  int _activeStrokeIndex = 0;

  SinhalaLetterModel? get _selectedLetter {
    if (_letters.isEmpty || _selectedIndex >= _letters.length) {
      return null;
    }

    return _letters[_selectedIndex];
  }

  @override
  void initState() {
    super.initState();

    // Letter writing is a vertical activity: a tall portrait board shows the
    // full glyph and gives a comfortable area to trace. Lock portrait while
    // this flow is on screen and restore the app's landscape default on exit.
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    if (widget.preloadedLetters.isNotEmpty) {
      _letters = widget.preloadedLetters;
      _selectedIndex = _resolveInitialIndex(widget.preloadedLetters);
      _isLoading = false;
      return;
    }

    _loadLetters();
  }

  @override
  void dispose() {
    // Letter writing is only entered from the portrait home screen, so keep
    // portrait on exit rather than forcing the app-wide landscape default.
    // Restoring landscape here would race the home screen's portrait
    // re-assertion and leave the home page sideways.
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _loadLetters() async {
    try {
      final letters = await _letterLoaderService.loadLetters();
      if (!mounted) {
        return;
      }

      setState(() {
        _letters = letters;
        _selectedIndex = _resolveInitialIndex(letters);
        _activeStrokeIndex = 0;
        _tracePoints = <Offset?>[];
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  int _resolveInitialIndex(List<SinhalaLetterModel> letters) {
    if (letters.isEmpty) {
      return 0;
    }

    final initialLetterId = widget.initialLetterId;
    if (initialLetterId == null || initialLetterId.isEmpty) {
      return 0;
    }

    final index = letters.indexWhere((letter) => letter.id == initialLetterId);
    return index >= 0 ? index : 0;
  }

  void _selectLetterById(String letterId) {
    if (_letters.isEmpty) {
      return;
    }

    final index = _letters.indexWhere((letter) => letter.id == letterId);
    if (index < 0 || index == _selectedIndex) {
      return;
    }

    setState(() {
      _selectedIndex = index;
      _activeStrokeIndex = 0;
      _tracePoints = <Offset?>[];
    });
  }

  void _openTracing(SinhalaLetterModel letter) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => LetterTracingScreen(letter: letter),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 220),
      ),
    );
  }

  void _clearTrace() {
    setState(() {
      _activeStrokeIndex = 0;
      _tracePoints = <Offset?>[];
    });
  }

  void _handlePanStart(DragStartDetails details) {
    setState(() {
      _tracePoints = [..._tracePoints, details.localPosition];
    });
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final point = details.localPosition;

    // TODO: Check touch point within stroke tolerance.
    // TODO: Prevent reverse writing.
    // TODO: Vibrate when outside path.
    setState(() {
      _tracePoints = [..._tracePoints, point];
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    // TODO: Move to next stroke after completion.
    setState(() {
      _tracePoints = [..._tracePoints, null];
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedLetter = _selectedLetter;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5EE),
      appBar: AppBar(
        title: const Text('Letter Practice'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Text(
                        'Failed to load letters.\n$_errorMessage',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFB91C1C)),
                      ),
                    )
                  : selectedLetter == null
                      ? const Center(
                          child: Text('No letters available.'),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // Reserve room for the header texts, selector row
                            // and the bottom stroke row so the board never
                            // pushes the column past the available height
                            // (which caused the bottom overflow in landscape).
                            const reservedHeight = 240.0;
                            final boardSize = math.max(
                              160.0,
                              math.min(
                                constraints.maxWidth,
                                constraints.maxHeight - reservedHeight,
                              ),
                            );

                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedLetter.displayName,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tap a letter, then press "Learn to write".',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    LetterSelectorWidget(
                                      letters: _letters,
                                      selectedLetterId: selectedLetter.id,
                                      onLetterSelected: _selectLetterById,
                                    ),
                                    const SizedBox(height: 24),
                                    Center(
                                      child: SizedBox(
                                        width: boardSize,
                                        height: boardSize,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            border: Border.all(
                                              color: Colors.black.withValues(
                                                alpha: 0.08,
                                              ),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.05),
                                                blurRadius: 18,
                                                offset: const Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            child: GestureDetector(
                                              behavior:
                                                  HitTestBehavior.opaque,
                                              onTap: () => _openTracing(
                                                  selectedLetter),
                                              onPanStart: _handlePanStart,
                                              onPanUpdate: _handlePanUpdate,
                                              onPanEnd: _handlePanEnd,
                                              child: CustomPaint(
                                                painter:
                                                    LetterPracticePainter(
                                                  letter: selectedLetter,
                                                  tracePoints: _tracePoints,
                                                  activeStrokeIndex:
                                                      _activeStrokeIndex,
                                                ),
                                                child:
                                                    const SizedBox.expand(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: () =>
                                            _openTracing(selectedLetter),
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF1565C0),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 16),
                                        ),
                                        icon: const Icon(
                                            Icons.draw_rounded),
                                        label: const Text(
                                          'Learn to write',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          'Stroke ${selectedLetter.strokes.isEmpty ? 0 : _activeStrokeIndex + 1}'
                                          ' / ${selectedLetter.strokes.length}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                        const Spacer(),
                                        TextButton.icon(
                                          onPressed: _clearTrace,
                                          icon: const Icon(
                                              Icons.refresh_rounded),
                                          label: const Text('Clear trace'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ),
    );
  }
}
