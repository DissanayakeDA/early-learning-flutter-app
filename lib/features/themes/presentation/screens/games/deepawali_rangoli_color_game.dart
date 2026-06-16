import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DeepawaliRangoliColorGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliRangoliColorGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliRangoliColorGame> createState() =>
      _DeepawaliRangoliColorGameState();
}

class _DeepawaliRangoliColorGameState extends State<DeepawaliRangoliColorGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The target color is Yellow
  final Color targetColor = Colors.yellow;
  final String targetColorName = 'කහ';
  bool _isCompleted = false;

  final List<Map<String, dynamic>> _colors = [
    {'color': Colors.red, 'name': 'රතු'},
    {'color': Colors.yellow, 'name': 'කහ'},
    {'color': Colors.blue, 'name': 'නිල්'},
  ];

  @override
  void initState() {
    super.initState();
    _colors.shuffle(); // Shuffle the options
    ThemeSounds.play('audio/themes/deepawali_rangoli_color_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_isCompleted) {
      return 'නියමයි! ඔයා රංගෝලි රටාව සාර්ථකව පාට කළා.';
    }
    return 'රංගෝලි රටාවට ගැලපෙන පාට තෝරලා සම්පූර්ණ කරමු.';
  }

  void _onColorSelected(Color color) {
    if (_isCompleted) return;

    if (color == targetColor) {
      setState(() {
        _isCompleted = true;
      });
      widget.activity.isCompleted = true;
      _successCtrl.forward();
      ThemeSounds.play('audio/themes/deepawali_rangoli_color_completed.mp3');
    } else {
      ThemeSounds.playWrongVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8338EC), // Purple
              Color(0xFFFF006E), // Pink
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_rangoli_color_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_rangoli_color_prompt.mp3');
                          }
                        },
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A1F2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Main Game Area ---
              Expanded(
                flex: 3,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Rangoli icon
                      Icon(
                        Icons.filter_vintage,
                        size: 200,
                        color: _isCompleted ? targetColor : Colors.white54,
                      ),
                      if (_isCompleted)
                        ScaleTransition(
                          scale: _successAnim,
                          child: const Center(
                            child: Text('🎉', style: TextStyle(fontSize: 120)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // --- Color Options ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                  ),
                  child: _isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _colors.map((colorMap) {
                            final color = colorMap['color'] as Color;
                            return GestureDetector(
                              onTap: () => _onColorSelected(color),
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 4),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 4))
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
