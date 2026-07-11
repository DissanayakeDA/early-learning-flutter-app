import 'package:flutter/material.dart';
import '../../models/theme_activity.dart';
import '../widgets/theme_header_bar.dart';
import '../../../../core/localization/tr.dart';

class ThemeGameScreen extends StatefulWidget {
  final ThemeActivity activity;

  const ThemeGameScreen({super.key, required this.activity});

  @override
  State<ThemeGameScreen> createState() => _ThemeGameScreenState();
}

class _ThemeGameScreenState extends State<ThemeGameScreen> {
  int _score = 0;
  bool _isCompleted = false;
  late List<Map<String, dynamic>> _items;
  late Map<String, dynamic> _target;

  @override
  void initState() {
    super.initState();
    _items = List<Map<String, dynamic>>.from(
        widget.activity.gameData['items'] ?? []);
    _target = widget.activity.gameData['target'] ?? {};
  }

  void _onItemDropped(Map<String, dynamic> item) {
    if (item['isCorrect'] == true &&
        !_items.firstWhere((i) => i['id'] == item['id'])['isDropped']) {
      setState(() {
        _score++;
        _items.firstWhere((i) => i['id'] == item['id'])['isDropped'] = true;
        if (_score >= _items.where((i) => i['isCorrect'] == true).length) {
          _isCompleted = true;
          widget.activity.isCompleted = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: Colors.orange,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double height = constraints.maxHeight;
            final double width = constraints.maxWidth;

            // Compute responsive item and target sizes
            final double itemSize = (width / (_items.length + 1.8)).clamp(60.0, 110.0);
            final double targetSize = (height * 0.32).clamp(130.0, 230.0);

            return Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        widget.activity.voicePrompt,
                        style: TextStyle(
                          fontSize: (width > 600) ? 22 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[900],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Draggable Items Row
                    SizedBox(
                      height: itemSize + 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _items.map((item) {
                          if (item['isDropped'] == true) {
                            return SizedBox(width: itemSize, height: itemSize);
                          }
                          return Draggable<Map<String, dynamic>>(
                            data: item,
                            feedback: Material(
                              color: Colors.transparent,
                              child: Container(
                                width: itemSize * 1.15,
                                height: itemSize * 1.15,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.orange, width: 2),
                                  boxShadow: const [
                                    BoxShadow(color: Colors.black26, blurRadius: 10)
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  item['name'],
                                  style: TextStyle(
                                    fontSize: (itemSize * 0.18).clamp(12.0, 20.0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Container(
                              width: itemSize,
                              height: itemSize,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Container(
                              width: itemSize,
                              height: itemSize,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.orange, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.orange.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                item['name'],
                                style: TextStyle(
                                  fontSize: (itemSize * 0.16).clamp(11.0, 18.0),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[900],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Drag Target
                    Expanded(
                      child: Center(
                        child: DragTarget<Map<String, dynamic>>(
                          onAccept: _onItemDropped,
                          builder: (context, candidateData, rejectedData) {
                            return Container(
                              width: targetSize,
                              height: targetSize,
                              decoration: BoxDecoration(
                                color: candidateData.isNotEmpty
                                    ? Colors.orange[200]
                                    : Colors.orange[100],
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.orange, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.orange.withOpacity(0.2),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: _isCompleted
                                  ? const Icon(Icons.star, color: Colors.amber, size: 80)
                                  : Text(
                                      _target['name'] ?? 'Target',
                                      style: TextStyle(
                                        fontSize: (targetSize * 0.12).clamp(16.0, 24.0),
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange[900],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (_isCompleted) ...[
                      const SizedBox(height: 12),
                      if (widget.activity.gameData['explanation'] != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange[800]!, width: 2),
                          ),
                          child: Text(
                            widget.activity.gameData['explanation']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.check_circle_rounded),
                          label: Text(
                            tr(context, 'නියමයි! ඊළඟට යමු', ta: 'மிக நன்று! அடுத்து செல்வோம்', en: 'Great! Let\'s go next'),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.none),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      const SizedBox(height: 20),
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
