import 'package:flutter/material.dart';
import '../../models/theme_activity.dart';

class ThemeGameScreen extends StatefulWidget {
  final ThemeActivity activity;

  const ThemeGameScreen({Key? key, required this.activity}) : super(key: key);

  @override
  _ThemeGameScreenState createState() => _ThemeGameScreenState();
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
      appBar: AppBar(
        title: Text(widget.activity.title),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.activity.voicePrompt,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _items.map((item) {
                if (item['isDropped'] == true) {
                  return const SizedBox(width: 100, height: 100);
                }
                return Draggable<Map<String, dynamic>>(
                  data: item,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 10)
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(item['name'],
                          style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                  childWhenDragging: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(item['name'],
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: Center(
              child: DragTarget<Map<String, dynamic>>(
                onAccept: _onItemDropped,
                builder: (context, candidateData, rejectedData) {
                  return Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      color: candidateData.isNotEmpty
                          ? Colors.orange[200]
                          : Colors.orange[100],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.orange, width: 4),
                    ),
                    alignment: Alignment.center,
                    child: _isCompleted
                        ? const Icon(Icons.star, color: Colors.amber, size: 100)
                        : Text(
                            _target['name'] ?? 'Target',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                  );
                },
              ),
            ),
          ),
          if (_isCompleted) ...[
            if (widget.activity.gameData['explanation'] != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange[800]!, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8)
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.activity.title.split('. ').last,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[900]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.activity.gameData['explanation']!,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('නියමයි! ඊළඟට යමු',
                    style: TextStyle(fontSize: 20)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
