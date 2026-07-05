import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/assets/app_assets.dart';

class DrawingMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const DrawingMissionWidget({super.key, required this.mission, required this.onProgress});

  @override
  ConsumerState<DrawingMissionWidget> createState() => _DrawingMissionWidgetState();
}

class DrawnPoint {
  final Offset? offset;
  final Color color;
  final double strokeWidth;

  DrawnPoint({this.offset, required this.color, required this.strokeWidth});
}

enum DrawingMode { pen, brush, highlight, eraser }

class _DrawingMissionWidgetState extends ConsumerState<DrawingMissionWidget> {
  final List<DrawnPoint> _points = [];
  
  Color _selectedColor = Colors.deepPurple;
  DrawingMode _mode = DrawingMode.pen;
  late String _instructionText;
  late String _audioPromptPath;

  final List<Color> _colors = [
    Colors.deepPurple,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.pink,
    Colors.black,
    Colors.brown,
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) AudioPlayer().play(AppAssets.audioSource(_audioPromptPath));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = ref.watch(languageControllerProvider).languageCode;
    _initThemeData(langCode);
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    if (widget.mission.themeId == 'THEME_SCHOOL') {
      _instructionText = isEn
          ? "Let's draw what the teacher asked 🏫 Use your imagination!"
          : (isTa
              ? "ஆசிரியை கூறியதை வரைவோம் 🏫 உங்கள் கற்பனையைப் பயன்படுத்துங்கள்!"
              : "ගුරුතුමිය දෙන ලද නිර්මාණය ඇඳීමු 🏫\nඔබේ කල්පනාව භාවිතා කරන්න!");
      _audioPromptPath = 'audio/fairy_draw_school.mp3';
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _instructionText = isEn
          ? "Let's draw the nature of the village 🌳 Use your imagination!"
          : (isTa
              ? "கிராமத்தின் இயற்கையை வரைவோம் 🌳 உங்கள் கற்பனையைப் பயன்படுத்துங்கள்!"
              : "ගමේ ස්වභාව සෞන්දර්යය ඇඳිමු 🌳\nඔබේ කල්පනාව භාවිතා කරන්න!");
      _audioPromptPath = 'audio/fairy_draw_village.mp3';
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      _instructionText = isEn
          ? "Let's draw farm vegetables 🏪 Use your imagination!"
          : (isTa
              ? "சந்தையின் காய்கறிகளை வரைவோம் 🏪 உங்கள் கற்பனையைப் பயன்படுத்துங்கள்!"
              : "ගොවිපොළේ ශාකාහාර ඇඳීමු 🏪\nඔබේ කල්පනාව භාවිතා කරන්න!");
      _audioPromptPath = 'audio/fairy_draw_market.mp3';
    } else {
      _instructionText = isEn
          ? "Draw your beautiful house with colors 🏠"
          : (isTa
              ? "உங்கள் அழகான வீட்டை வண்ணங்களுடன் வரையுங்கள் 🏠"
              : "ඔයාගේ ලස්සන ගෙදර පාට පාටින් ඇඳින්න 🏠");
      _audioPromptPath = 'audio/fairy_draw_home.mp3';
    }
  }

  void _addPoint(Offset offset) {
    Color color;
    double width;
    switch (_mode) {
      case DrawingMode.pen:
        color = _selectedColor;
        width = 6.0; // Thicker cute lines
        break;
      case DrawingMode.brush:
        color = _selectedColor;
        width = 16.0;
        break;
      case DrawingMode.highlight:
        color = _selectedColor.withOpacity(0.4);
        width = 28.0;
        break;
      case DrawingMode.eraser:
        color = Colors.white; // Assuming white canvas
        width = 50.0;
        break;
    }
    _points.add(DrawnPoint(offset: offset, color: color, strokeWidth: width));
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _addPoint(details.localPosition);
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _addPoint(details.localPosition);
      if (_points.length < 100) {
        widget.onProgress(_points.length / 100.0);
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _points.add(DrawnPoint(offset: null, color: Colors.transparent, strokeWidth: 0));
    });
  }

  void _finishDrawing() {
    AudioPlayer().play(AppAssets.audioSource('audio/correct.mp3'));
    widget.onProgress(1.0);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.white.withOpacity(0.4),
        builder: (_) => FeedbackPopup(
          isSuccess: true,
          onAction: () async {
            final prefs = await SharedPreferences.getInstance();
            int currentUnlocked = prefs.getInt('unlockedThemeCount') ?? 1;
            
            int completedThemeIndex = 0;
            if (widget.mission.themeId == 'THEME_HOME') {
              completedThemeIndex = 0;
            } else if (widget.mission.themeId == 'THEME_SCHOOL') {
              completedThemeIndex = 1;
            } else if (widget.mission.themeId == 'THEME_VILLAGE') {
              completedThemeIndex = 2;
            } else if (widget.mission.themeId == 'THEME_MARKET') {
              completedThemeIndex = 3;
            }

            if (completedThemeIndex == currentUnlocked - 1) {
              await prefs.setInt('unlockedThemeCount', currentUnlocked + 1);
            }

            if (!mounted) return;
            final nextMission = MissionModel()
              ..missionId = 'M_DEMO_006'
              ..themeId = widget.mission.themeId
              ..activityType = 'memory_game';
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
            );
          },
        ),
      );
    });
  }

  void _showColorPicker() {
    AudioPlayer().play(AppAssets.audioSource('audio/pop.mp3'));
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "🎨",
                style: TextStyle(fontSize: 40),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: _colors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      AudioPlayer().play(AppAssets.audioSource('audio/tap.mp3'));
                      setState(() {
                        _selectedColor = color;
                        if (_mode == DrawingMode.eraser) {
                          _mode = DrawingMode.pen;
                        }
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color && _mode != DrawingMode.eraser ? Colors.black26 : Colors.transparent, 
                          width: 5
                        ),
                        boxShadow: [
                          if (_selectedColor == color && _mode != DrawingMode.eraser)
                            const BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                        ]
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }
    );
  }

  // Soft Cute colors
  Color get _toolbarBg {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL': return const Color(0xFFE3F2FD);
      case 'THEME_MARKET': return const Color(0xFFFFF3E0);
      case 'THEME_VILLAGE': return const Color(0xFFE8F5E9);
      default: return const Color(0xFFFFFDF7);
    }
  }

  Color get _toolbarBorder {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL': return const Color(0xFF90CAF9);
      case 'THEME_MARKET': return const Color(0xFFFFCC80);
      case 'THEME_VILLAGE': return const Color(0xFFA5D6A7);
      default: return const Color(0xFFFFE082);
    }
  }

  Widget _buildHintBackground() {
    if (widget.mission.themeId == 'THEME_SCHOOL') {
      return Center(child: Text('🎒', style: TextStyle(fontSize: 180, color: Colors.black.withOpacity(0.05))));
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      return Center(child: Text('🌳', style: TextStyle(fontSize: 180, color: Colors.black.withOpacity(0.05))));
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('🍎', style: TextStyle(fontSize: 80, color: Colors.black.withOpacity(0.05))), const SizedBox(width: 20), Text('🥕', style: TextStyle(fontSize: 80, color: Colors.black.withOpacity(0.05)))]),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('🍌', style: TextStyle(fontSize: 80, color: Colors.black.withOpacity(0.05))), const SizedBox(width: 20), Text('🍇', style: TextStyle(fontSize: 80, color: Colors.black.withOpacity(0.05)))]),
          ],
        )
      );
    } else {
      return Center(child: Text('🏠', style: TextStyle(fontSize: 180, color: Colors.black.withOpacity(0.05))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          // Instruction card
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: () => AudioPlayer().play(AppAssets.audioSource(_audioPromptPath)),
          ),
          
          const SizedBox(height: 16),

          // Drawing Canvas
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: _toolbarBorder.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))
                ],
                border: Border.all(color: _toolbarBorder, width: 6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  children: [
                    _buildHintBackground(),
                    
                    // Canvas strictly clipped to bounds
                    GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: Container(
                        color: Colors.transparent, // Ensures taps are registered everywhere
                        width: double.infinity,
                        height: double.infinity,
                        child: CustomPaint(
                          painter: DrawingPainter(points: _points),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),

          // Actions Palette (Soft Cartoon Toolbar)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: _toolbarBg.withOpacity(0.95),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: _toolbarBorder,
                width: 5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _toolbarBorder.withOpacity(0.3), 
                  blurRadius: 15, 
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildToolButton('🖍️', DrawingMode.pen),
                _buildToolButton('🖍️✨', DrawingMode.highlight), // Emoji doesn't have a good highlighter, so combo
                _buildToolButton('🖌️', DrawingMode.brush),
                _buildToolButton('🧽', DrawingMode.eraser),
                
                // Color Palette Button
                GestureDetector(
                  onTap: _showColorPicker,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _mode == DrawingMode.eraser ? Colors.grey.shade300 : _selectedColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: Center(
                      child: Text('🎨', style: TextStyle(fontSize: 24, color: _mode == DrawingMode.eraser ? Colors.grey : Colors.white)),
                    ),
                  ),
                ),
                
                // Done Button
                GestureDetector(
                  onTap: _finishDrawing,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: const Center(
                      child: Icon(Icons.check_rounded, color: Colors.white, size: 36),
                    ),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildToolButton(String emoji, DrawingMode mode) {
    bool isSelected = _mode == mode;
    return GestureDetector(
      onTap: () {
        AudioPlayer().play(AppAssets.audioSource('audio/tap.mp3'));
        setState(() => _mode = mode);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? _toolbarBorder : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: _toolbarBorder.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
              : null,
        ),
        child: Center(
          child: Text(
            emoji,
            style: TextStyle(fontSize: mode == DrawingMode.highlight ? 18 : 28),
          ),
        ),
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<DrawnPoint> points;

  DrawingPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i].offset != null && points[i + 1].offset != null) {
        Paint paint = Paint()
          ..color = points[i].color
          ..strokeCap = StrokeCap.round
          ..strokeWidth = points[i].strokeWidth;
        canvas.drawLine(points[i].offset!, points[i + 1].offset!, paint);
      } else if (points[i].offset != null && points[i + 1].offset == null) {
        Paint paint = Paint()
          ..color = points[i].color
          ..strokeCap = StrokeCap.round
          ..strokeWidth = points[i].strokeWidth;
        canvas.drawPoints(ui.PointMode.points, [points[i].offset!], paint);
      }
    }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
