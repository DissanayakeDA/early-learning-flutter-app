import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/sinhala_letter_model.dart';
import '../../data/services/letter_loader_service.dart';
import '../painters/letter_practice_painter.dart';
import '../widgets/letter_selector_widget.dart';
import 'letter_tracing_screen.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/entities/enums.dart' as app_enums;

enum _LetterScript { sinhala, tamil }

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
  _LetterScript _activeScript = ProgressRepository.instance.selectedLanguage == app_enums.AppLanguage.tamil
      ? _LetterScript.tamil
      : _LetterScript.sinhala;

  SinhalaLetterModel? get _selectedLetter {
    if (_letters.isEmpty || _selectedIndex < 0 || _selectedIndex >= _letters.length) {
      return null;
    }
    return _letters[_selectedIndex];
  }

  List<SinhalaLetterModel> get _visibleLetters {
    final filtered = _letters.where((letter) {
      return _scriptOf(letter) == _activeScript;
    }).toList(growable: false);

    return filtered.isEmpty ? _letters : filtered;
  }

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    if (widget.preloadedLetters.isNotEmpty) {
      _letters = widget.preloadedLetters;
      _selectedIndex = _resolveInitialIndex(widget.preloadedLetters);
      _activeScript = _scriptOf(_letters[_selectedIndex]);
      _isLoading = false;
      return;
    }

    _loadLetters();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _loadLetters() async {
    try {
      final letters = await _letterLoaderService.loadLetters();

      if (!mounted) return;

      setState(() {
        _letters = letters;
        _selectedIndex = _resolveInitialIndex(letters);
        _activeScript = letters.isEmpty
            ? _LetterScript.sinhala
            : _scriptOf(letters[_selectedIndex]);
        _activeStrokeIndex = 0;
        _tracePoints = <Offset?>[];
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  int _resolveInitialIndex(List<SinhalaLetterModel> letters) {
    if (letters.isEmpty) return 0;

    final initialLetterId = widget.initialLetterId;
    if (initialLetterId != null && initialLetterId.isNotEmpty) {
      final index = letters.indexWhere((letter) => letter.id == initialLetterId);
      if (index >= 0) return index;
    }

    final preferredScript = ProgressRepository.instance.selectedLanguage == app_enums.AppLanguage.tamil
        ? _LetterScript.tamil
        : _LetterScript.sinhala;
    final preferredIndex = letters.indexWhere((letter) => _scriptOf(letter) == preferredScript);
    return preferredIndex >= 0 ? preferredIndex : 0;
  }

  _LetterScript _scriptOf(SinhalaLetterModel letter) {
    final char = letter.char;
    final hasTamil = char.runes.any((rune) => rune >= 0x0B80 && rune <= 0x0BFF);
    return hasTamil ? _LetterScript.tamil : _LetterScript.sinhala;
  }

  void _selectScript(_LetterScript script) {
    if (_activeScript == script) return;

    final firstIndex = _letters.indexWhere((letter) => _scriptOf(letter) == script);
    if (firstIndex < 0) return;

    setState(() {
      _activeScript = script;
      _selectedIndex = firstIndex;
      _activeStrokeIndex = 0;
      _tracePoints = <Offset?>[];
    });
  }

  void _selectLetterById(String letterId) {
    if (_letters.isEmpty) return;

    final index = _letters.indexWhere((letter) => letter.id == letterId);
    if (index < 0 || index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
      _activeScript = _scriptOf(_letters[index]);
      _activeStrokeIndex = 0;
      _tracePoints = <Offset?>[];
    });
  }

  void _openTracing(SinhalaLetterModel letter) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => LetterTracingScreen(letter: letter),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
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
    setState(() {
      _tracePoints = [..._tracePoints, details.localPosition];
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _tracePoints = [..._tracePoints, null];
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedLetter = _selectedLetter;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7EA),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _ErrorView(errorMessage: _errorMessage!)
                : selectedLetter == null
                    ? Center(child: Text(ProgressRepository.instance.selectedLanguage == app_enums.AppLanguage.tamil ? 'எழுத்துகள் இல்லை.' : 'අකුරු නැහැ.'))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          const reservedHeight = 330.0;
                          final boardSize = math.max(
                            220.0,
                            math.min(
                              constraints.maxWidth - 32,
                              constraints.maxHeight - reservedHeight,
                            ),
                          );

                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 36,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _TopBar(
                                    activeScript: _activeScript,
                                  ),
                                  const SizedBox(height: 18),

                                  _LanguageTabs(
                                    activeScript: _activeScript,
                                    onSelected: _selectScript,
                                  ),
                                  const SizedBox(height: 18),

                                  _LetterTitleCard(
                                    letter: selectedLetter,
                                    activeScript: _activeScript,
                                  ),
                                  const SizedBox(height: 18),

                                  LetterSelectorWidget(
                                    letters: _visibleLetters,
                                    selectedLetterId: selectedLetter.id,
                                    onLetterSelected: _selectLetterById,
                                  ),
                                  const SizedBox(height: 20),

                                  Center(
                                    child: SizedBox(
                                      width: boardSize,
                                      height: boardSize,
                                      child: _PracticeBoard(
                                        letter: selectedLetter,
                                        tracePoints: _tracePoints,
                                        activeStrokeIndex: _activeStrokeIndex,
                                        onTap: () => _openTracing(selectedLetter),
                                        onPanStart: _handlePanStart,
                                        onPanUpdate: _handlePanUpdate,
                                        onPanEnd: _handlePanEnd,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  _LearnButton(
                                    activeScript: _activeScript,
                                    onPressed: () => _openTracing(selectedLetter),
                                  ),
                                  const SizedBox(height: 12),

                                  _BottomStatusRow(
                                    activeScript: _activeScript,
                                    activeStrokeIndex: _activeStrokeIndex,
                                    strokeCount: selectedLetter.strokes.length,
                                    onClear: _clearTrace,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.activeScript,
  });

  final _LetterScript activeScript;

  @override
  Widget build(BuildContext context) {
    final title = activeScript == _LetterScript.sinhala
        ? 'අකුරු ලියමු'
        : 'எழுத்து பயிற்சி';

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageTabs extends StatelessWidget {
  const _LanguageTabs({
    required this.activeScript,
    required this.onSelected,
  });

  final _LetterScript activeScript;
  final ValueChanged<_LetterScript> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withOpacity(0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'සිංහල',
              icon: 'අ',
              selected: activeScript == _LetterScript.sinhala,
              selectedColor: const Color(0xFF0D8B6F),
              onTap: () => onSelected(_LetterScript.sinhala),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TabButton(
              label: 'தமிழ்',
              icon: 'ப',
              selected: activeScript == _LetterScript.tamil,
              selectedColor: const Color(0xFF7C3AED),
              onTap: () => onSelected(_LetterScript.tamil),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 54,
      decoration: BoxDecoration(
        color: selected ? selectedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                icon,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : const Color(0xFF334155),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterTitleCard extends StatelessWidget {
  const _LetterTitleCard({
    required this.letter,
    required this.activeScript,
  });

  final SinhalaLetterModel letter;
  final _LetterScript activeScript;

  @override
  Widget build(BuildContext context) {
    final subtitle = activeScript == _LetterScript.sinhala
        ? 'අකුර තෝරලා ලියන්න ඉගෙන ගමු'
        : 'எழுத்தை தேர்ந்து எழுத கற்போம்';

    final color = activeScript == _LetterScript.sinhala
        ? const Color(0xFF0D8B6F)
        : const Color(0xFF7C3AED);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.12),
            Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              letter.char,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  letter.displayName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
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

class _PracticeBoard extends StatelessWidget {
  const _PracticeBoard({
    required this.letter,
    required this.tracePoints,
    required this.activeStrokeIndex,
    required this.onTap,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final SinhalaLetterModel letter;
  final List<Offset?> tracePoints;
  final int activeStrokeIndex;
  final VoidCallback onTap;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(
          color: const Color(0xFFE7DCC8),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: LetterPracticePainter(
                  letter: letter,
                  tracePoints: tracePoints,
                  activeStrokeIndex: activeStrokeIndex,
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7EA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  letter.char,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                onPanStart: onPanStart,
                onPanUpdate: onPanUpdate,
                onPanEnd: onPanEnd,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearnButton extends StatelessWidget {
  const _LearnButton({
    required this.activeScript,
    required this.onPressed,
  });

  final _LetterScript activeScript;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = activeScript == _LetterScript.sinhala
        ? 'ලියන්න ඉගෙන ගමු'
        : 'எழுத கற்போம்';

    final color = activeScript == _LetterScript.sinhala
        ? const Color(0xFF1565C0)
        : const Color(0xFF7C3AED);

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        icon: const Icon(Icons.draw_rounded),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _BottomStatusRow extends StatelessWidget {
  const _BottomStatusRow({
    required this.activeScript,
    required this.activeStrokeIndex,
    required this.strokeCount,
    required this.onClear,
  });

  final _LetterScript activeScript;
  final int activeStrokeIndex;
  final int strokeCount;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final clearLabel = activeScript == _LetterScript.sinhala
        ? 'මකන්න'
        : 'அழிக்க';

    final strokeLabel = activeScript == _LetterScript.sinhala
        ? 'ඉර ${strokeCount == 0 ? 0 : activeStrokeIndex + 1} / $strokeCount'
        : 'வரி ${strokeCount == 0 ? 0 : activeStrokeIndex + 1} / $strokeCount';

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            strokeLabel,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF334155),
            ),
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: onClear,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(clearLabel),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.errorMessage,
  });

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          ProgressRepository.instance.selectedLanguage == app_enums.AppLanguage.tamil ? 'எழுத்துகளை load செய்ய முடியவில்லை.\n$errorMessage' : 'අකුරු load කරන්න බැරි වුණා.\n$errorMessage',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFB91C1C),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}



