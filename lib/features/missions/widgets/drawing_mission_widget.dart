import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'feedback_popup.dart';

import '../../../core/models/mission_model.dart';
import '../../theme_map/screens/theme_map_screen.dart';
import '../screens/mission_screen.dart';

class DrawingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const DrawingMissionWidget({Key? key, required this.mission, required this.onProgress}) : super(key: key);

  @override
  State<DrawingMissionWidget> createState() => _DrawingMissionWidgetState();
}

class DrawnPoint {
  final Offset? offset;
  final Color color;
  final double strokeWidth;

  DrawnPoint({this.offset, required this.color, required this.strokeWidth});
}

class _DrawingMissionWidgetState extends State<DrawingMissionWidget> {
  final List<DrawnPoint> _points = [];
  bool _hasDrawn = false;
  
  Color _selectedColor = Colors.deepPurple;
  double _strokeWidth = 8.0;
  bool _isEraser = false;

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

  void _onPanStart(DragStartDetails details) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    // Adjust local position relative to the canvas offset (which is roughly calculated by gesture local pos inside the container)
    // Actually, wrap GestureDetector in a Builder or use its context to get local position.
    // Wait, the better way is to use details.localPosition if the GestureDetector is exactly the size of the canvas.
    setState(() {
      _points.add(DrawnPoint(
        offset: details.localPosition, 
        color: _isEraser ? Colors.white : _selectedColor, 
        strokeWidth: _isEraser ? 30.0 : _strokeWidth
      ));
      _hasDrawn = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _points.add(DrawnPoint(
        offset: details.localPosition, 
        color: _isEraser ? Colors.white : _selectedColor, 
        strokeWidth: _isEraser ? 30.0 : _strokeWidth
      ));
      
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

  void _clearCanvas() {
    setState(() {
      _points.clear();
      _hasDrawn = false;
      widget.onProgress(0.0);
    });
  }

  void _finishDrawing() {
    widget.onProgress(1.0);
    Future.delayed(const Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => FeedbackPopup(
          isSuccess: true,
          onAction: () {
            if (widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET'
                || widget.mission.themeId == 'THEME_VILLAGE') {
              // Return to the map
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ThemeMapScreen()),
                (route) => route.isFirst,
              );
            } else {
              Navigator.of(context).pop();
            }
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
                        _isEraser = false;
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
                          color: _selectedColor == color && !_isEraser ? Colors.black26 : Colors.transparent, 
                          width: 4
                        ),
                        boxShadow: [
                          if (_selectedColor == color && !_isEraser)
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
          // Instruction - Moved to top
          Container(
            margin: const EdgeInsets.only(top: 8, left: 24, right: 24, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: (isSchool || isVillage || isMarket) ? Colors.white.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: isVillage ? Colors.tealAccent.withOpacity(0.4) : (isSchool ? Colors.pinkAccent.withOpacity(0.4) : (isMarket ? Colors.orangeAccent.withOpacity(0.4) : Colors.black12)), blurRadius: 10, offset: const Offset(0, 4))
              ],
              border: Border.all(color: isVillage ? Colors.greenAccent : (isSchool ? Colors.pinkAccent : (isMarket ? Colors.orangeAccent : Colors.purple.shade300)), width: 3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.brush_rounded, color: isVillage ? Colors.greenAccent : (isSchool ? Colors.pinkAccent : (isMarket ? Colors.orangeAccent : Colors.purple)), size: 28),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    isVillage ? "ඔයාගේ ලස්සන ගම අදින්න." : (isSchool ? "ඔයාගේ ලස්සන පාසල් බෑගය අදින්න." : (isMarket ? "ලස්සන පළතුරු කූඩයක් පාට කරමු." : "ඔයාගේ ලස්සන ගේදර අදින්න.")),
                    style: TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.w900, 
                      color: (isSchool || isVillage || isMarket) ? Colors.white : Colors.purpleAccent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          
          // Drawing Canvas - Expanded to take more space
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                          ? Image.asset(
                              'assets/images/market_drawing_outline.png',
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                              color: Colors.grey.shade100,
                              colorBlendMode: BlendMode.modulate,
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            decoration: BoxDecoration(
              color: isSchool ? Colors.black.withOpacity(0.4) : Colors.white.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Clear Canvas
                FloatingActionButton(
                  heroTag: 'clearBtn',
                  backgroundColor: Colors.red.shade400,
                  onPressed: _clearCanvas,
                  child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                ),
                
                // Color Palette Button
                FloatingActionButton(
                  heroTag: 'colorBtn',
                  backgroundColor: _isEraser ? Colors.grey.shade300 : _selectedColor,
                  onPressed: _showColorPicker,
                  child: Icon(Icons.palette_rounded, color: _isEraser ? Colors.grey.shade600 : Colors.white, size: 30),
                ),
                
                // Eraser Button
                FloatingActionButton(
                  heroTag: 'eraserBtn',
                  backgroundColor: _isEraser ? Colors.pink : Colors.white,
                  onPressed: () {
                    setState(() {
                      _isEraser = !_isEraser;
                    });
                  },
                  child: Icon(Icons.auto_fix_high_rounded, color: _isEraser ? Colors.white : Colors.grey.shade600),
                ),
                
                // Done Button
                ElevatedButton.icon(
                  onPressed: _finishDrawing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
                  label: const Text(
                    "ඉවරයි",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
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
