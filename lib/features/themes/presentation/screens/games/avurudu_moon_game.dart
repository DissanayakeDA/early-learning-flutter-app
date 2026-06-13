import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/utils/tts_helper.dart';

class AvuruduMoonGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule? module;

  const AvuruduMoonGame({super.key, required this.activity, this.module});

  @override
  State<AvuruduMoonGame> createState() => _AvuruduMoonGameState();
}

class _AvuruduMoonGameState extends State<AvuruduMoonGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<Map<String, dynamic>> _allItems = [
    {'emoji': '🌙', 'name': 'හඳ', 'label': 'හඳ', 'isSky': true},
    {'emoji': '🚗', 'name': 'කාර් එක', 'label': 'කාර්', 'isSky': false},
    {'emoji': '⭐', 'name': 'තරු', 'label': 'තරු', 'isSky': true},
    {'emoji': '🌳', 'name': 'ගහ', 'label': 'ගහ', 'isSky': false},
    {'emoji': '☁️', 'name': 'වලාකුළු', 'label': 'වලාකුළු', 'isSky': true},
    {'emoji': '🐟', 'name': 'මාළුවා', 'label': 'මාළු', 'isSky': false},
  ];

  final Set<String> _foundSkyItems = {};
  bool _showError = false;
  bool _showInfoPanel = false;
  String _lastErrorItem = '';

  int _stage = 1;
  bool _stage2Completed = false;
  bool _showStage2Error = false;
  String _selectedStage2Moon = '';

  final List<Map<String, dynamic>> _moonPhases = [
    {'emoji': '🌕', 'label': 'පසළොස්වක පෝය හඳ', 'isCorrect': false},
    {'emoji': '🌙', 'label': 'රන්වන් අඩ සඳ', 'isCorrect': true},
    {'emoji': '🌗', 'label': 'අඩ හඳ', 'isCorrect': false},
    {'emoji': '🌑', 'label': 'අමාවක හඳ', 'isCorrect': false},
  ];

  int get _totalSkyItems => _allItems.where((item) => item['isSky']).length;
  bool get _isCompleted =>
      _foundSkyItems.length == _totalSkyItems && _stage2Completed;

  late AnimationController _starController;
  late AnimationController _moonGlowController;
  late AnimationController _infoPanelController;
  late AnimationController _brainBounceController;
  late AnimationController _successController;

  late Animation<double> _moonGlowAnim;
  late Animation<double> _infoPanelAnimation;
  late Animation<double> _brainBounceAnim;
  late Animation<double> _successAnim;

  final List<_StarParticle> _stars = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    TtsHelper.speak('අහසේ තියෙන දේවල් හොයමු! පහළ ඇති රූප වලින් තෝරා ගන්න.');

    // Generate random stars
    for (int i = 0; i < 30; i++) {
      _stars.add(_StarParticle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble() * 0.7,
        size: 2.0 + _rng.nextDouble() * 4,
        opacity: 0.4 + _rng.nextDouble() * 0.6,
        phase: _rng.nextDouble() * pi * 2,
      ));
    }

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _moonGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _moonGlowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _moonGlowController, curve: Curves.easeInOut),
    );

    _infoPanelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _infoPanelAnimation = CurvedAnimation(
      parent: _infoPanelController,
      curve: Curves.easeOutCubic,
    );

    _brainBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _brainBounceAnim = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _brainBounceController, curve: Curves.easeInOut),
    );

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim =
        CurvedAnimation(parent: _successController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _starController.dispose();
    _moonGlowController.dispose();
    _infoPanelController.dispose();
    _brainBounceController.dispose();
    _successController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _handleItemTap(Map<String, dynamic> item) {
    if (_foundSkyItems.length == _totalSkyItems) return;

    if (item['isSky']) {
      setState(() {
        _foundSkyItems.add(item['name']);
        _showError = false;
      });

      if (_foundSkyItems.length == _totalSkyItems) {
        TtsHelper.speak('ජය! අහසේ ඔක්කොම දේවල් හොයා ගත්තා! ඊළඟට යමු!');
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() {
              _stage = 2;
            });
            TtsHelper.speak('නව වසර උදාවේ බලන රන්වන් අඩ සඳ තෝරන්න.');
          }
        });
      } else {
        final remaining = _totalSkyItems - _foundSkyItems.length;
        TtsHelper.speak('නියමයි! තව දේවල් $remaining ක් අහසේ තියෙනවා. ඒවා තෝරන්න.');
      }
    } else {
      setState(() {
        _showError = true;
        _lastErrorItem = item['label'];
      });
      TtsHelper.speak('අයියෝ! ${item['label']} අහසේ නැහැ. අහසේ තියෙන හඳ, තරු හෝ වලාකුළු තෝරන්න.');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showError = false);
      });
    }
  }

  void _handleStage2Select(Map<String, dynamic> phase) {
    if (_stage2Completed) return;

    if (phase['isCorrect'] as bool) {
      setState(() {
        _stage2Completed = true;
        _showStage2Error = false;
        widget.activity.isCompleted = true;
      });
      _successController.forward();
      TtsHelper.speak('විශිෂ්ටයි! ඔයා නිවැරදිව රන්වන් අඩ සඳ තෝරා ගත්තා! චාරිත්‍රය සම්පූර්ණයි!');
    } else {
      setState(() {
        _showStage2Error = true;
        _selectedStage2Moon = phase['label'] as String;
      });
      TtsHelper.speak('අයියෝ වැරදියි! නව වසර උදාවේ බලන රන්වන් අඩ සඳ තෝරන්න.');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showStage2Error = false);
      });
    }
  }

  void _toggleInfoPanel() {
    setState(() => _showInfoPanel = !_showInfoPanel);
    if (_showInfoPanel) {
      _infoPanelController.forward();
    } else {
      _infoPanelController.reverse();
    }
  }

  void _goToCompletion() {
    if (widget.module != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AvuruduCompletionScreen(
            completedActivity: widget.activity,
            module: widget.module!,
            builtSkyItems: Set<String>.from(_foundSkyItems),
          ),
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  String get _speechText {
    if (_stage == 1) {
      if (_foundSkyItems.length == _totalSkyItems)
        return '🌟 ජය! අහසේ ඔක්කොම දේවල් හොයා ගත්තා! ඊළඟට යමු!';
      if (_showError) return '😅 "$_lastErrorItem" අහසේ නෑ! ආයෙත් බලමු!';
      final found = _foundSkyItems.length;
      if (found == 0)
        return '🌙 හෙයි! අහසේ තියෙන දේවල් හොයමු!\nපහළ ඇති දේවල් ගෙන් තෝරා ගන්නකෝ!';
      if (found == 1) return '✨ නියමයි! ආයෙමත් අහසේ දේ හොයමු!';
      if (found == 2) return '⭐ හොඳයි! තව එකක් ඉතිරියි!';
      return '🎉 හොඳ කළා!';
    } else {
      if (_stage2Completed)
        return '🎉 විශිෂ්ටයි! ඔයා නිවැරදිව රන්වන් අඩ සඳ තෝරා ගත්තා! චාරිත්‍රය සම්පූර්ණයි! 🌟';
      if (_showStage2Error)
        return '😅 "$_selectedStage2Moon" නෙවෙයි. නව වසර උදාවේ බලන "රන්වන් අඩ සඳ" 🌙 තෝරන්න!';
      return '🌙 අලුත් අවුරුදු උදාවේදී අපි බලන්නේ "රන්වන් අඩ සඳ" (Crescent Moon) චාරිත්‍රයයි. රන්වන් අඩ සඳ 🌙 තෝරන්න!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: const CustomPaint(
              painter: AvuruduGardenPainter(
                showSun: false,
                showMoon: false,
                showStars: false,
                skyTopColor: Color(0xFF060B27),
                skyMidColor: Color(0xFF0D1B5C),
                skyBotColor: Color(0xFF1A237E),
                backHillTopColor: Color(0xFF1B5E20),
                foreHillTopColor: Color(0xFF2E7D32),
              ),
            ),
          ),
          SafeArea(
          child: Column(
            children: [
              // ── Animated Sky Scene / Moon Phase selection ───────────────
              Expanded(
                flex: 4,
                child: AnimatedBuilder(
                  animation:
                      Listenable.merge([_starController, _moonGlowController]),
                  builder: (context, _) {
                    return Stack(
                      children: [
                        // Background twinkling stars (always visible)
                        ..._stars.map((star) {
                          final twinkle = (sin(_starController.value * pi * 2 +
                                      star.phase) +
                                  1) /
                              2;
                          return Positioned(
                            left: star.x * size.width,
                            top: star.y * (size.height * 0.4),
                            child: Opacity(
                              opacity: star.opacity * (0.5 + twinkle * 0.5),
                              child: Container(
                                width: star.size,
                                height: star.size,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.white.withValues(alpha: 0.5),
                                      blurRadius: star.size,
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // Stage 2 target crescent moon show (if completed) or question mark (if not)
                        if (_stage == 2) ...[
                          Center(
                            child: _stage2Completed
                                ? Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: 140,
                                        height: 140,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.amber
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 40,
                                              spreadRadius: 15,
                                            )
                                          ],
                                        ),
                                      ),
                                      const Text('🌙',
                                          style: TextStyle(fontSize: 100)),
                                    ],
                                  )
                                : Container(
                                    width: 110,
                                    height: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Colors.white.withValues(alpha: 0.15),
                                      border: Border.all(
                                          color: Colors.amber
                                              .withValues(alpha: 0.5),
                                          width: 2.5),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text('?',
                                        style: TextStyle(
                                            fontSize: 46,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.bold)),
                                  ),
                          )
                        ] else ...[
                          // Discovered stars (big sparkle stars in sky)
                          if (_foundSkyItems.contains('තරු')) ...[
                            Positioned(
                                top: 60, left: 30, child: _buildSparkle(30)),
                            Positioned(
                                top: 30, left: 120, child: _buildSparkle(20)),
                            Positioned(
                                top: 80, left: 200, child: _buildSparkle(25)),
                            Positioned(
                                top: 25, right: 60, child: _buildSparkle(22)),
                          ],

                          // Clouds (appear when found)
                          if (_foundSkyItems.contains('වලාකුළු')) ...[
                            Positioned(
                              top: 110,
                              left: 10,
                              child: AnimatedOpacity(
                                opacity: 1.0,
                                duration: const Duration(milliseconds: 600),
                                child: const Text('☁️',
                                    style: TextStyle(fontSize: 65)),
                              ),
                            ),
                            Positioned(
                              top: 55,
                              left: 140,
                              child: const Text('☁️',
                                  style: TextStyle(fontSize: 40)),
                            ),
                          ],

                          // Moon (center-right, large, glowing)
                          Positioned(
                            top: 20,
                            right: 30,
                            child: GestureDetector(
                              onTap: _toggleInfoPanel,
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  // Outer glow ring
                                  Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.amber.withValues(
                                              alpha: 0.08 +
                                                  _moonGlowAnim.value * 0.2),
                                          blurRadius:
                                              40 + _moonGlowAnim.value * 20,
                                          spreadRadius:
                                              15 + _moonGlowAnim.value * 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Moon emoji
                                  Text(
                                    _foundSkyItems.contains('හඳ') ? '🌙' : '🌑',
                                    style: const TextStyle(fontSize: 90),
                                  ),
                                  // Tap hint badge
                                  if (!_showInfoPanel)
                                    Positioned(
                                      bottom: -18,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.amber
                                              .withValues(alpha: 0.9),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.amber
                                                  .withValues(alpha: 0.4),
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                        child: const Text(
                                          'තට්ටු කරන්න',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A237E),
                                          ),
                                        ),
                                      ),
                                    ),
                                  // Sparkle decoration
                                  Positioned(
                                    top: -15,
                                    right: -8,
                                    child: Opacity(
                                      opacity: 0.7 + _moonGlowAnim.value * 0.3,
                                      child: const Text('✨',
                                          style: TextStyle(fontSize: 18)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Progress chips (top-left) showing found items
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text('🌙 ',
                                          style: TextStyle(fontSize: 13)),
                                      Text(
                                        '${_foundSkyItems.length} / $_totalSkyItems',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Moon info panel (slides up)
                          AnimatedBuilder(
                            animation: _infoPanelAnimation,
                            builder: (context, child) {
                              return Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 1),
                                    end: Offset.zero,
                                  ).animate(_infoPanelAnimation),
                                  child: FadeTransition(
                                    opacity: _infoPanelAnimation,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                            child: GestureDetector(
                              onTap: _toggleInfoPanel,
                              child: Container(
                                margin:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF1A237E)
                                          .withValues(alpha: 0.97),
                                      const Color(0xFF283593)
                                          .withValues(alpha: 0.97),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.6),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.amber
                                            .withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.amber
                                                .withValues(alpha: 0.5),
                                            width: 1.5),
                                      ),
                                      child: const Text('🌙',
                                          style: TextStyle(fontSize: 30)),
                                    ),
                                    const SizedBox(width: 14),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'නව සඳ බැලීම 🌙',
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.amber,
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            'නව වසරේ ශුභ ආරම්භය සිහිකිරීම සඳහා සඳ නැරඹීම සිදු කරනවා. අලුත් අවුරුදු උදාවේදී සඳ නැරඹීම ශ්‍රී ලාංකේය ජනප්‍රිය සිරිතකි.',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.close_rounded,
                                        color: Colors.white54, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),

              // ── Brain Mascot + Speech Bubble ─────────────────────────
              AnimatedBuilder(
                animation: _brainBounceAnim,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _brainBounceAnim.value),
                    child: child,
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Brain mascot
                        GestureDetector(
                          onTap: () => TtsHelper.speak(_speechText),
                          child: Image.asset(
                            'assets/images/brain_guide.png',
                            height: 72,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Text('🧠', style: TextStyle(fontSize: 45)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Speech bubble pointing left
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            decoration: BoxDecoration(
                              color:
                                  (_stage == 1 ? _showError : _showStage2Error)
                                      ? const Color(0xFFFFEBEE)
                                      : _isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(18),
                                bottomRight: Radius.circular(18),
                                bottomLeft: Radius.circular(18),
                              ),
                              border: Border.all(
                                color: (_stage == 1
                                        ? _showError
                                        : _showStage2Error)
                                    ? Colors.red.shade200
                                    : _isCompleted
                                        ? Colors.green.shade300
                                        : Colors.amber.shade200,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              _speechText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: (_stage == 1
                                        ? _showError
                                        : _showStage2Error)
                                    ? Colors.red[800]
                                    : _isCompleted
                                        ? Colors.green[800]
                                        : const Color(0xFF1A237E),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Items Selection Panel ─────────────────────────────────
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      // Panel title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              _stage == 1
                                  ? 'අහසේ තියෙන දේ තෝරන්න'
                                  : 'නව සඳ 🌙 තෝරන්න',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Items Grid
                      Expanded(
                        child: _stage == 1
                            ? GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _allItems.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 0.9,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                                itemBuilder: (context, index) {
                                  final item = _allItems[index];
                                  final isFound =
                                      _foundSkyItems.contains(item['name']);

                                  return GestureDetector(
                                    onTap: () => _handleItemTap(item),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 350),
                                      curve: Curves.easeOut,
                                      decoration: BoxDecoration(
                                        color: isFound
                                            ? Colors.white
                                                .withValues(alpha: 0.15)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isFound
                                              ? Colors.greenAccent
                                                  .withValues(alpha: 0.6)
                                              : Colors.amber.shade200,
                                          width: 2.5,
                                        ),
                                        boxShadow: isFound
                                            ? []
                                            : [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.15),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              AnimatedScale(
                                                scale: isFound ? 0.65 : 1.0,
                                                duration: const Duration(
                                                    milliseconds: 350),
                                                curve: Curves.easeOut,
                                                child: Opacity(
                                                  opacity: isFound ? 0.35 : 1.0,
                                                  child: Text(
                                                    item['emoji'],
                                                    style: const TextStyle(
                                                        fontSize: 50),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                item['label'],
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: isFound
                                                      ? Colors.white54
                                                      : Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                          // Checkmark overlay for found items
                                          if (isFound)
                                            Positioned(
                                              top: 6,
                                              right: 6,
                                              child: const Icon(
                                                Icons.check_circle_rounded,
                                                color: Colors.greenAccent,
                                                size: 22,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _moonPhases.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.6,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                                itemBuilder: (context, index) {
                                  final item = _moonPhases[index];
                                  final isCorrect = item['isCorrect'] as bool;
                                  final isSelectedWrong = _showStage2Error &&
                                      _selectedStage2Moon == item['label'];

                                  return GestureDetector(
                                    onTap: () => _handleStage2Select(item),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      decoration: BoxDecoration(
                                        color: _stage2Completed && isCorrect
                                            ? Colors.green
                                                .withValues(alpha: 0.2)
                                            : isSelectedWrong
                                                ? Colors.red
                                                    .withValues(alpha: 0.2)
                                                : Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: _stage2Completed && isCorrect
                                              ? Colors.greenAccent
                                              : isSelectedWrong
                                                  ? Colors.redAccent
                                                  : Colors.amber.shade200,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.1),
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
                                          )
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(item['emoji'],
                                              style: const TextStyle(
                                                  fontSize: 36)),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['label'],
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  _stage2Completed && isCorrect
                                                      ? Colors.green[800]
                                                      : isSelectedWrong
                                                          ? Colors.red[800]
                                                          : Colors.amber[900],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      // Next button on completion
                      if (_isCompleted) ...[
                        const SizedBox(height: 8),
                        ScaleTransition(
                          scale: _successAnim,
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _goToCompletion,
                              icon: const Icon(Icons.star_rounded, size: 22),
                              label: const Text('නියමයි! ඊළඟට යමු 🎉',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber[500],
                                foregroundColor: const Color(0xFF1A237E),
                                elevation: 8,
                                shadowColor:
                                    Colors.amber.withValues(alpha: 0.5),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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

  Widget _buildSparkle(double size) {
    return AnimatedBuilder(
      animation: _starController,
      builder: (_, __) {
        final scale = 0.8 + sin(_starController.value * pi * 2) * 0.2;
        return Transform.scale(
          scale: scale,
          child: Text('⭐', style: TextStyle(fontSize: size)),
        );
      },
    );
  }
}

class _StarParticle {
  final double x, y, size, opacity, phase;
  const _StarParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.phase,
  });
}
