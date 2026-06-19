import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';

import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

class DrawingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const DrawingMissionWidget({super.key, required this.mission, required this.onProgress});

  @override
  State<DrawingMissionWidget> createState() => _DrawingMissionWidgetState();
}

class DrawnPoint {
  final Offset? offset;
  final Color color;
  final double strokeWidth;

  DrawnPoint({this.offset, required this.color, required this.strokeWidth});
}

enum DrawingMode { pen, brush, highlight, eraser }

class _DrawingMissionWidgetState extends State<DrawingMissionWidget> {
  final List<DrawnPoint> _points = [];
  
  Color _selectedColor = Colors.deepPurple;
  DrawingMode _mode = DrawingMode.pen;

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

  void _addPoint(Offset offset) {
    Color color;
    double width;
    switch (_mode) {
      case DrawingMode.pen:
        color = _selectedColor;
        width = 4.0;
        break;
      case DrawingMode.brush:
        color = _selectedColor;
        width = 12.0;
        break;
      case DrawingMode.highlight:
        color = _selectedColor.withValues(alpha: 0.4);
        width = 24.0;
        break;
      case DrawingMode.eraser:
        color = Colors.white;
        width = 40.0;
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
      
      // Update progress slightly as they draw to give feedback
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
    widget.onProgress(1.0);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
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
            // Proceed to memory_game (next in sequence)
            final nextMission = MissionModel()
              ..missionId = 'M_DEMO_005'
              ..themeId = widget.mission.themeId
              ..activityType = 'memory_game'
              ..learningOutcomes = []
              ..evidenceTypes = [];
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                  builder: (_) => MissionScreen(mission: nextMission)),
            );
          },
        ),
      );
    });
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "පාටක් තෝරගමු",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: _colors.map((color) {
                  return GestureDetector(
                    onTap: () {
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
                          width: 4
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

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    return Container(
      decoration: BoxDecoration(
        gradient: isVillage ? LinearGradient(
          colors: [Colors.green.shade900, Colors.teal.shade800, Colors.green.shade700],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : isSchool ? LinearGradient(
          colors: [Colors.purple.shade900, Colors.pink.shade900],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : isMarket ? LinearGradient(
          colors: [Colors.deepOrange.shade900, Colors.amber.shade900],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : null,
        color: (!isSchool && !isVillage && !isMarket) ? const Color(0xFFF3E5F5) : null,
      ),
      child: Column(
        children: [
          // Instruction card with voice
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: widget.mission.themeId == 'THEME_SCHOOL'
                ? 'ගුරුතුමිය දෙන ලද නිර්මාණය ඇඳීමු 🏫\nඔබේ කල්පනාව භාවිතා කරන්න!'
                : widget.mission.themeId == 'THEME_VILLAGE'
                    ? 'ගමේ ස්වභාව සෞන්දර්යය ඇඳිමු 🌳\nඔබේ කල්පනාව භාවිතා කරන්න!'
                    : widget.mission.themeId == 'THEME_MARKET'
                        ? 'ගොවිපොළේ ශාකාහාර ඇඳීමු 🏪\nඔබේ කල්පනාව භාවිතා කරන්න!'
                        : 'ඔයාගේ ලස්සන ගෙදර පාට පාටින් ඇඳින්න 🏠',
            onPlayAudio: () {
              final path = widget.mission.themeId == 'THEME_SCHOOL'
                  ? 'audio/fairy_draw_school.mp3'
                  : widget.mission.themeId == 'THEME_VILLAGE'
                      ? 'audio/fairy_draw_village.mp3'
                      : widget.mission.themeId == 'THEME_MARKET'
                          ? 'audio/fairy_draw_market.mp3'
                          : 'audio/fairy_draw_home.mp3';
              AudioPlayer().play(AssetSource(path));
            },
          ),
          // Drawing Canvas - Expanded to take more space
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8))],
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    // Hint outline of a house, bag or fruit basket
                    Center(
                      child: isMarket
                          ? const Opacity(
                              opacity: 0.12,
                              child: Stack(
                                children: [
                                  Positioned(top: 40, left: 40, child: Text('🍎', style: TextStyle(fontSize: 80))),
                                  Positioned(top: 60, right: 40, child: Text('🍌', style: TextStyle(fontSize: 90))),
                                  Positioned(top: 200, left: 60, child: Text('🥕', style: TextStyle(fontSize: 100))),
                                  Positioned(top: 220, right: 60, child: Text('🍇', style: TextStyle(fontSize: 85))),
                                  Positioned(bottom: 50, left: 50, child: Text('🍆', style: TextStyle(fontSize: 90))),
                                  Positioned(bottom: 70, right: 50, child: Text('🍉', style: TextStyle(fontSize: 95))),
                                ],
                              ),
                            )
                          : Icon(
                              isVillage ? Icons.cottage_rounded : (isSchool ? Icons.backpack_outlined : Icons.home_outlined), 
                              size: 250, 
                              color: Colors.grey.shade100,
                            ),
                    ),
                    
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
          
          // Actions Palette
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: isSchool ? Colors.black.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Pen Button
                IconButton(
                  onPressed: () => setState(() => _mode = DrawingMode.pen),
                  icon: Icon(Icons.edit_rounded, color: _mode == DrawingMode.pen ? _selectedColor : Colors.grey.shade600, size: 28),
                ),
                
                // Highlight Button
                IconButton(
                  onPressed: () => setState(() => _mode = DrawingMode.highlight),
                  icon: Icon(Icons.border_color_rounded, color: _mode == DrawingMode.highlight ? _selectedColor : Colors.grey.shade600, size: 28),
                ),
                
                // Brush (Painting) Button
                IconButton(
                  onPressed: () => setState(() => _mode = DrawingMode.brush),
                  icon: Icon(Icons.brush_rounded, color: _mode == DrawingMode.brush ? _selectedColor : Colors.grey.shade600, size: 28),
                ),
                
                // Eraser Button (custom rubber look)
                GestureDetector(
                  onTap: () => setState(() => _mode = DrawingMode.eraser),
                  child: Container(
                    width: 32,
                    height: 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: const LinearGradient(colors: [Colors.pinkAccent, Colors.lightBlueAccent], stops: [0.6, 0.6]),
                      border: Border.all(color: _mode == DrawingMode.eraser ? Colors.deepPurple : Colors.grey.shade600, width: 2),
                      boxShadow: _mode == DrawingMode.eraser ? [const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))] : null,
                    ),
                  ),
                ),
                
                // Color Palette Button
                FloatingActionButton(
                  heroTag: 'colorBtn',
                  mini: true,
                  backgroundColor: _mode == DrawingMode.eraser ? Colors.grey.shade300 : _selectedColor,
                  onPressed: _showColorPicker,
                  child: Icon(Icons.palette_rounded, color: _mode == DrawingMode.eraser ? Colors.grey.shade600 : Colors.white, size: 24),
                ),
                
                // Done Button
                ElevatedButton.icon(
                  onPressed: _finishDrawing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
                  label: const Text(
                    "ඉවරයි",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                )
              ],
            ),
          ),
        ],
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
