import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

// ═══════════════════════════════════════════════════════════════
//  DATA MODEL
// ═══════════════════════════════════════════════════════════════
class SoundQuestion {
  final String textToSpeak;
  final String correctAnswer;
  final List<String> options;
  final String hint; // shown above orb

  SoundQuestion({
    required this.textToSpeak,
    required this.correctAnswer,
    required this.options,
    this.hint = '',
  });
}

// ═══════════════════════════════════════════════════════════════
//  WIDGET
// ═══════════════════════════════════════════════════════════════
class EidListeningGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidListeningGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidListeningGame> createState() => _EidListeningGameState();
}

class _EidListeningGameState extends State<EidListeningGame>
    with TickerProviderStateMixin {
  // ── Controllers ──────────────────────────────────────────────
  late AnimationController _bgStarCtrl;
  late AnimationController _moonGlowCtrl;
  late AnimationController _orbPulseCtrl;
  late AnimationController _orbRippleCtrl;
  late AnimationController _progressCtrl;
  late AnimationController _optionsCtrl;
  late AnimationController _successCtrl;
  late AnimationController _waveCtrl;

  // ── Animations ───────────────────────────────────────────────
  late Animation<double> _bgStarAnim;
  late Animation<double> _moonGlowAnim;
  late Animation<double> _orbPulseAnim;
  late Animation<double> _orbRippleAnim;
  late Animation<double> _waveAnim;
  late Animation<double> _successAnim;
  late List<Animation<double>> _optionAnims;

  // ── State ────────────────────────────────────────────────────
  int _currentQ = 0;
  bool _isPlaying = false;
  String? _selectedOption;
  bool? _wasCorrect;

  // ── Particles ────────────────────────────────────────────────
  final _rng = math.Random(42);
  late final List<_NightStar> _stars;
  late final List<_FloatingLantern> _lanterns;

  // ── Questions ────────────────────────────────────────────────
  final List<SoundQuestion> _questions = [
    SoundQuestion(
      textToSpeak: 'අල්ලාහු අක්බර්... පල්ලියේ අදාන් හඬ ඇසෙනවා.',
      correctAnswer: '🕌',
      options: ['🕌', '🌙', '🎈'],
      hint: 'ශබ්දය හොඳින් ඇහෙනවාද?',
    ),
    SoundQuestion(
      textToSpeak: 'චිරි චිරි... රාමසාන් තෑගි සූදානම්.',
      correctAnswer: '🎁',
      options: ['🎁', '🕌', '🌴'],
      hint: 'කුමක්ද ඒ ශබ්දය?',
    ),
    SoundQuestion(
      textToSpeak: 'සිලි සිලි... රසවත් රටඉඳි ගසෙන් කඩාගමු.',
      correctAnswer: '🌴',
      options: ['🌴', '🎈', '🎁'],
      hint: 'ගසේ ශබ්දයක් ඇහෙනවා!',
    ),
    SoundQuestion(
      textToSpeak: 'පොප්... ලස්සන රාමසාන් බැලුම් පිපිරුණා.',
      correctAnswer: '🎈',
      options: ['🎈', '🕌', '🌙'],
      hint: 'පිපිරෙන ශබ්දයක් ඇහෙනවා!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/eid_listening_prompt.mp3');

    _stars = List.generate(65, (_) => _NightStar(_rng));
    _lanterns = List.generate(6, (_) => _FloatingLantern(_rng));

    for (final q in _questions) {
      q.options.shuffle();
    }

    // Background star twinkle — long cycle
    _bgStarCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
    _bgStarAnim = Tween<double>(begin: 0, end: 1).animate(_bgStarCtrl);

    // Moon glow breathing
    _moonGlowCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _moonGlowAnim = Tween<double>(begin: 0.65, end: 1.0).animate(
        CurvedAnimation(parent: _moonGlowCtrl, curve: Curves.easeInOut));

    // Orb idle pulse
    _orbPulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _orbPulseAnim = Tween<double>(begin: 0.94, end: 1.06).animate(
        CurvedAnimation(parent: _orbPulseCtrl, curve: Curves.easeInOut));

    // Ripple expand
    _orbRippleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
    _orbRippleAnim = Tween<double>(begin: 0, end: 1).animate(_orbRippleCtrl);

    // Sound wave bars
    _waveCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _waveAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _waveCtrl, curve: Curves.easeInOut));

    // Progress bar fill
    _progressCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
        value: 0.0);

    // Option cards stagger-in
    _optionsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _optionAnims = List.generate(3, (i) {
      final s = i * 0.18;
      return CurvedAnimation(
          parent: _optionsCtrl,
          curve: Interval(s, (s + 0.55).clamp(0.0, 1.0),
              curve: Curves.elasticOut));
    });
    _optionsCtrl.forward();

    // Completion
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _bgStarCtrl.dispose();
    _moonGlowCtrl.dispose();
    _orbPulseCtrl.dispose();
    _orbRippleCtrl.dispose();
    _waveCtrl.dispose();
    _progressCtrl.dispose();
    _optionsCtrl.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────
  bool get _isCompleted => _currentQ >= _questions.length;

  void _playSound() async {
    if (_isPlaying || _isCompleted) return;
    setState(() => _isPlaying = true);
    await TtsHelper.speak(_questions[_currentQ].textToSpeak);
    if (mounted) setState(() => _isPlaying = false);
  }

  void _selectOption(String opt) async {
    if (_isCompleted || _selectedOption != null) return;
    final correct = _questions[_currentQ].correctAnswer == opt;

    setState(() {
      _selectedOption = opt;
      _wasCorrect = correct;
    });

    if (correct) {
      ThemeSounds.play('audio/themes/eid_listening_correct.mp3');
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;

      setState(() {
        _currentQ++;
        _selectedOption = null;
        _wasCorrect = null;
      });

      _progressCtrl.animateTo(
          _currentQ / _questions.length,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut);

      if (_isCompleted) {
        widget.activity.isCompleted = true;
        ThemeSounds.play('audio/themes/eid_listening_completed.mp3');
        _successCtrl.forward();
      } else {
        _optionsCtrl.reset();
        _optionsCtrl.forward();
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) _playSound();
      }
    } else {
      ThemeSounds.play('audio/themes/eid_listening_wrong.mp3');
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(() { _selectedOption = null; _wasCorrect = null; });
    }
  }

  // ══════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.activity.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: Colors.white,
            shadows: [Shadow(color: Color(0xFFFFD700), blurRadius: 10)],
          ),
        ),
      ),
      body: Stack(
        children: [
          // ── 1. Sky gradient ──────────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF02000E), // Near black cosmos
                    Color(0xFF07022A), // Deep indigo
                    Color(0xFF110650), // Rich navy
                    Color(0xFF1C1060), // Violet-navy
                    Color(0xFF0F1E3A), // Dark teal horizon
                  ],
                  stops: [0.0, 0.2, 0.45, 0.70, 1.0],
                ),
              ),
            ),
          ),

          // ── 2. Star field ─────────────────────────────────────
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgStarAnim,
              builder: (_, __) => CustomPaint(
                painter: _StarFieldPainter(
                    stars: _stars, t: _bgStarAnim.value, screenSize: size),
              ),
            ),
          ),

          // ── 3. Floating lanterns ──────────────────────────────
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgStarAnim,
              builder: (_, __) => CustomPaint(
                painter: _FloatingLanternPainter(
                    lanterns: _lanterns,
                    t: _bgStarAnim.value,
                    screenSize: size),
              ),
            ),
          ),

          // ── 4. Crescent moon ─────────────────────────────────
          Positioned(
            top: 70,
            right: 20,
            child: AnimatedBuilder(
              animation: _moonGlowAnim,
              builder: (_, __) => _buildMoon(),
            ),
          ),

          // ── 5. Bottom mosque silhouette ──────────────────────
          const Positioned(
            bottom: 0, left: 0, right: 0,
            child: _MosqueSilhouette(),
          ),

          // ── 6. Main content ───────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Fairy guide card
                _buildFairyCard(),

                // Progress bar
                _buildProgressBar(),

                const SizedBox(height: 8),

                // Sound orb OR success
                Expanded(
                  flex: 5,
                  child: Center(
                    child: _isCompleted
                        ? _buildSuccessWidget()
                        : _buildSoundOrb(),
                  ),
                ),

                // Option cards
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  child: _isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : _buildAnswerCards(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Moon widget ─────────────────────────────────────────────
  Widget _buildMoon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700)
                    .withValues(alpha: 0.3 * _moonGlowAnim.value),
                blurRadius: 40,
                spreadRadius: 18,
              ),
            ],
          ),
        ),
        Opacity(
          opacity: _moonGlowAnim.value,
          child: const Text('🌙', style: TextStyle(fontSize: 50)),
        ),
      ],
    );
  }

  // ── Fairy Guide card ─────────────────────────────────────────
  Widget _buildFairyCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0B1330).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: const Color(0xFFFFD700).withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.1),
              blurRadius: 16,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _isCompleted
                  ? ThemeSounds.play('audio/themes/eid_listening_completed.mp3')
                  : ThemeSounds.play('audio/themes/eid_listening_prompt.mp3'),
              child: Image.asset(
                'assets/images/fairy_guide.png',
                height: 56,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Text('🧚', style: TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: _isCompleted
                      ? const Color(0xFF003320).withValues(alpha: 0.9)
                      : const Color(0xFF131D40).withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                    bottomLeft: Radius.circular(15),
                  ),
                  border: Border.all(
                    color: _isCompleted
                        ? const Color(0xFF00E676)
                        : const Color(0xFFFFD700).withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: HighlightedTtsText(
                  text: _isCompleted
                      ? 'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා.'
                      : widget.activity.voicePrompt,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _isCompleted
                        ? const Color(0xFF69F0AE)
                        : const Color(0xFFFFE082),
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Progress bar ─────────────────────────────────────────────
  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ප්‍රශ්නය ${_isCompleted ? _questions.length : _currentQ + 1} / ${_questions.length}',
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: List.generate(_questions.length, (i) {
                  final done = i < _currentQ;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Icon(
                        done ? Icons.star_rounded : Icons.star_outline_rounded,
                        key: ValueKey(done),
                        size: 24,
                        color: done
                            ? const Color(0xFFFFD700)
                            : Colors.white24,
                        shadows: done
                            ? [const Shadow(
                                color: Color(0xFFFFD700), blurRadius: 8)]
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _progressCtrl,
            builder: (_, __) {
              return Container(
                height: 7,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FractionallySizedBox(
                  widthFactor: _progressCtrl.value == 0 && _currentQ == 0
                      ? 0
                      : _currentQ / _questions.length,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF6B00)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Sound Orb ────────────────────────────────────────────────
  Widget _buildSoundOrb() {
    return GestureDetector(
      onTap: _playSound,
      child: AnimatedBuilder(
        animation: Listenable.merge(
            [_orbPulseAnim, _orbRippleAnim, _waveAnim]),
        builder: (_, __) {
          return SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ── Ripple rings when playing ──
                if (_isPlaying)
                  for (int r = 0; r < 3; r++)
                    _RippleRing(
                      progress: (_orbRippleAnim.value + r / 3) % 1.0,
                      baseSize: 160,
                      maxExpand: 80,
                      color: const Color(0xFFFFD700),
                    ),

                // ── Ambient glow halo ──
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isPlaying
                                ? const Color(0xFFFFD700)
                                : const Color(0xFF8338EC))
                            .withValues(alpha: _isPlaying ? 0.5 : 0.25),
                        blurRadius: _isPlaying ? 60 : 30,
                        spreadRadius: _isPlaying ? 16 : 4,
                      ),
                    ],
                  ),
                ),

                // ── Main orb circle ──
                Transform.scale(
                  scale: _orbPulseAnim.value,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.3, -0.3),
                        radius: 0.9,
                        colors: _isPlaying
                            ? [
                                const Color(0xFFFFFF80),
                                const Color(0xFFFFB300),
                                const Color(0xFFE65100),
                              ]
                            : [
                                const Color(0xFF3730A3),
                                const Color(0xFF1E1565),
                                const Color(0xFF0A0532),
                              ],
                      ),
                      border: Border.all(
                        color: _isPlaying
                            ? const Color(0xFFFFD700)
                            : const Color(0xFF7C3AED),
                        width: 3.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        Icon(
                          _isPlaying
                              ? Icons.graphic_eq_rounded
                              : Icons.play_circle_fill_rounded,
                          size: 68,
                          color: _isPlaying
                              ? Colors.white
                              : const Color(0xFFFFD700),
                          shadows: [
                            Shadow(
                              color: (_isPlaying
                                      ? Colors.white
                                      : const Color(0xFFFFD700))
                                  .withValues(alpha: 0.7),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Status text
                        Text(
                          _isPlaying ? 'ශබ්දය ඇහෙනවා...' : 'ස්පර්ශ කරන්න',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _isPlaying
                                ? Colors.white70
                                : const Color(0xFFFFD700)
                                    .withValues(alpha: 0.8),
                            letterSpacing: 0.3,
                          ),
                        ),

                        // Sound wave bars (when playing)
                        if (_isPlaying) ...[
                          const SizedBox(height: 8),
                          _buildWaveBars(),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── Hint tag at top ──
                if (!_isPlaying && _currentQ < _questions.length)
                  Positioned(
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFF4338CA)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _questions[_currentQ].hint,
                        style: const TextStyle(
                          color: Color(0xFFFFE082),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWaveBars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (i) {
        final phase = i * math.pi / 6;
        return AnimatedBuilder(
          animation: _waveAnim,
          builder: (_, __) {
            final h = 6.0 + 14.0 *
                (math.sin(_waveAnim.value * math.pi * 2 + phase) + 1) / 2;
            return Container(
              width: 4,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  // ── Answer cards ─────────────────────────────────────────────
  Widget _buildAnswerCards() {
    if (_currentQ >= _questions.length) return const SizedBox();
    final opts = _questions[_currentQ].options;
    final correct = _questions[_currentQ].correctAnswer;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(opts.length, (i) {
        final opt = opts[i];
        final isSelected = _selectedOption == opt;
        final isCorrect = opt == correct;

        // Color logic
        Color topColor, botColor, borderColor, glowColor;
        if (isSelected) {
          if (isCorrect) {
            topColor = const Color(0xFF006B35);
            botColor = const Color(0xFF003D1E);
            borderColor = const Color(0xFF00E676);
            glowColor = const Color(0xFF00E676);
          } else {
            topColor = const Color(0xFF6B0020);
            botColor = const Color(0xFF3D0010);
            borderColor = const Color(0xFFFF1744);
            glowColor = const Color(0xFFFF1744);
          }
        } else {
          topColor = const Color(0xFF1E1565);
          botColor = const Color(0xFF0A0532);
          borderColor = const Color(0xFFFFD700).withValues(alpha: 0.5);
          glowColor = const Color(0xFFFFD700);
        }

        return ScaleTransition(
          scale: _optionAnims[i],
          child: GestureDetector(
            onTap: () => _selectOption(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [topColor, botColor],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: isSelected ? 0.65 : 0.2),
                    blurRadius: isSelected ? 24 : 10,
                    spreadRadius: isSelected ? 4 : 0,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(opt, style: const TextStyle(fontSize: 52)),
                  // Tick / cross overlay
                  if (isSelected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? const Color(0xFF00E676)
                              : const Color(0xFFFF1744),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCorrect ? Icons.check_rounded : Icons.close_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Success widget ───────────────────────────────────────────
  Widget _buildSuccessWidget() {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 96)),
          const SizedBox(height: 12),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF6B00)],
            ).createShader(bounds),
            child: const Text(
              'සුපිරි!',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'ඔයා ශබ්ද හඳුනාගත්තා! 🌙⭐',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFFFFE082),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  RIPPLE RING WIDGET
// ═══════════════════════════════════════════════════════════════
class _RippleRing extends StatelessWidget {
  final double progress;
  final double baseSize;
  final double maxExpand;
  final Color color;

  const _RippleRing({
    required this.progress,
    required this.baseSize,
    required this.maxExpand,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final size = baseSize + maxExpand * progress;
    final alpha = (1.0 - progress) * 0.55;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: alpha.clamp(0.0, 1.0)),
          width: 2.5 * (1.0 - progress * 0.7),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  MOSQUE SILHOUETTE (bottom decoration)
// ═══════════════════════════════════════════════════════════════
class _MosqueSilhouette extends StatelessWidget {
  const _MosqueSilhouette();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF02000E).withValues(alpha: 0.85),
                    const Color(0xFF02000E),
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('🕌', style: TextStyle(fontSize: 34)),
                Text('🌙', style: TextStyle(fontSize: 20)),
                Text('🕌', style: TextStyle(fontSize: 44)),
                Text('⭐', style: TextStyle(fontSize: 15)),
                Text('🕌', style: TextStyle(fontSize: 28)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  STAR FIELD PAINTER
// ═══════════════════════════════════════════════════════════════
class _NightStar {
  final double x, y, size, speed, phase;
  _NightStar(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble() * 0.65,
        size = 0.8 + rng.nextDouble() * 2.4,
        speed = 0.3 + rng.nextDouble() * 1.2,
        phase = rng.nextDouble() * math.pi * 2;
}

class _StarFieldPainter extends CustomPainter {
  final List<_NightStar> stars;
  final double t;
  final Size screenSize;

  _StarFieldPainter(
      {required this.stars, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in stars) {
      final tw = (math.sin(t * math.pi * 2 * s.speed + s.phase) + 1) / 2;
      paint.color = Colors.white.withValues(alpha: 0.18 + 0.82 * tw);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.size * (0.55 + 0.45 * tw),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// ═══════════════════════════════════════════════════════════════
//  FLOATING LANTERNS PAINTER (ambient background)
// ═══════════════════════════════════════════════════════════════
class _FloatingLantern {
  final double x, y, speed, size, phase;
  final Color color;

  _FloatingLantern(math.Random rng)
      : x = rng.nextDouble(),
        y = 0.3 + rng.nextDouble() * 0.4,
        speed = 0.02 + rng.nextDouble() * 0.04,
        size = 10 + rng.nextDouble() * 14,
        phase = rng.nextDouble() * math.pi * 2,
        color = [
          const Color(0xFFFF6B00),
          const Color(0xFFFFD700),
          const Color(0xFFE91E63),
          const Color(0xFF9C27B0),
        ][rng.nextInt(4)];
}

class _FloatingLanternPainter extends CustomPainter {
  final List<_FloatingLantern> lanterns;
  final double t;
  final Size screenSize;

  _FloatingLanternPainter(
      {required this.lanterns, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final l in lanterns) {
      final rise = (l.y - t * l.speed) % 0.7;
      final sway = l.x + 0.03 * math.sin(t * math.pi * 2 + l.phase);
      final alpha = (math.sin(t * math.pi * 2 * 0.5 + l.phase) + 1) / 2;

      // Glow
      paint.color = l.color.withValues(alpha: 0.06 * (0.5 + alpha * 0.5));
      canvas.drawCircle(
        Offset(sway * size.width, rise * size.height),
        l.size * 2.0,
        paint,
      );

      // Lantern body
      paint.color = l.color.withValues(alpha: 0.20 + 0.15 * alpha);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(sway * size.width, rise * size.height),
          width: l.size,
          height: l.size * 1.3,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
