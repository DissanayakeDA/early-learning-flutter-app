import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(0.0, 0.62),
        end: const Alignment(0.0, -0.05),
        targets: const [
          Alignment(-0.42, 0.62),
          Alignment(0.0, 0.62),
          Alignment(0.42, 0.62),
          Alignment(0.0, -0.05),
        ],
      );
    });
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
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (_isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_rangoli_color_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_rangoli_color_prompt.mp3');
                  }
                },
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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
                      // Beautiful flower mandala emoji representing Rangoli
                      ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          _isCompleted ? targetColor : Colors.white60,
                          BlendMode.srcIn,
                        ),
                        child: const Text(
                          '🏵️',
                          style: TextStyle(fontSize: 200, fontFamily: 'Roboto'),
                        ),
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
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFFB703).withValues(alpha: 0.7),
                      width: 3.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB703).withValues(alpha: 0.15),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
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
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3.5),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 6,
                                        offset: Offset(0, 3))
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
