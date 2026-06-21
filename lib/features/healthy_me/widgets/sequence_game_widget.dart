import 'package:flutter/material.dart';

class SequenceGameWidget extends StatefulWidget {
  final Map<String, dynamic> gameData;
  final String languageCode;
  final VoidCallback onCompleted;

  const SequenceGameWidget({
    required this.gameData,
    required this.onCompleted,
    this.languageCode = 'si',
    super.key,
  });

  @override
  State<SequenceGameWidget> createState() => _SequenceGameWidgetState();
}

class _SequenceGameWidgetState extends State<SequenceGameWidget> {
  late List<Map<String, dynamic>> _currentSteps;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final originalSteps = List<Map<String, dynamic>>.from(widget.gameData['steps']);
    
    List<Map<String, dynamic>> resolvedSteps = [];
    if (widget.languageCode == 'ta' && widget.gameData['tamil'] != null) {
      final tamilSteps = List<Map<String, dynamic>>.from(widget.gameData['tamil']['steps']);
      for (final orig in originalSteps) {
        final tam = tamilSteps.firstWhere(
          (t) => t['id'] == orig['id'],
          orElse: () => <String, dynamic>{},
        );
        resolvedSteps.add({
          ...orig,
          'text': tam['text'] ?? orig['text'],
        });
      }
    } else if (widget.languageCode == 'en' && widget.gameData['english'] != null) {
      final englishSteps = List<Map<String, dynamic>>.from(widget.gameData['english']['steps']);
      for (final orig in originalSteps) {
        final eng = englishSteps.firstWhere(
          (t) => t['id'] == orig['id'],
          orElse: () => <String, dynamic>{},
        );
        resolvedSteps.add({
          ...orig,
          'text': eng['text'] ?? orig['text'],
        });
      }
    } else {
      resolvedSteps = List.from(originalSteps);
    }
    
    // Scramble the steps
    _currentSteps = List.from(resolvedSteps)..shuffle();
    _isSuccess = false;
  }

  void _checkOrder() {
    bool correct = true;
    for (int i = 0; i < _currentSteps.length; i++) {
      if (_currentSteps[i]['correctOrder'] != i) {
        correct = false;
        break;
      }
    }

    if (correct) {
      setState(() {
        _isSuccess = true;
      });
      // Delay slightly to show success checkmark before celebration
      Future.delayed(const Duration(milliseconds: 1000), () {
        widget.onCompleted();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.languageCode == 'ta';

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                color: const Color(0xFFE0F2F1),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.languageCode == 'en'
                              ? 'Drag the cards up or down to arrange them in the correct sequence!'
                              : isTamil
                                  ? 'கார்டுகளை மேலே அல்லது கீழே இழுத்து (Drag) சரியான வரிசையில் அடுக்கவும்!'
                                  : 'කාඩ්පත් උඩ හෝ පහළට ඇද (Drag) නිවැරදි පියවර අනුපිළිවෙලට සකසන්න!',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D8B6F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.transparent,
                ),
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _currentSteps.length,
                  itemBuilder: (context, index) {
                    final step = _currentSteps[index];
                    final isCorrectPos = step['correctOrder'] == index;

                    return Card(
                      key: ValueKey(step['id']),
                      elevation: _isSuccess ? 8 : 2,
                      color: _isSuccess
                          ? const Color(0xFFC8E6C9)
                          : (isCorrectPos ? const Color(0xFFE8F5E9) : Colors.white),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: _isSuccess
                              ? Colors.green
                              : (isCorrectPos
                                  ? Colors.green.shade200
                                  : Colors.grey.shade300),
                          width: isCorrectPos ? 2 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _isSuccess
                                ? Colors.green
                                : (isCorrectPos
                                    ? Colors.green.shade100
                                    : Colors.grey.shade100),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _isSuccess
                                ? '✅'
                                : (isCorrectPos ? '✨' : '${index + 1}'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isSuccess || isCorrectPos
                                  ? Colors.green.shade800
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                        title: Text(
                          step['text'],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        trailing: const Icon(Icons.drag_handle_rounded,
                            color: Colors.grey),
                      ),
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    if (_isSuccess) return;
                    setState(() {
                      // ReorderableListView reports newIndex as the slot *before*
                      // removal, so compensate when dragging an item downward.
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _currentSteps.removeAt(oldIndex);
                      _currentSteps.insert(newIndex, item);
                    });
                    _checkOrder();
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: _initializeGame,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(widget.languageCode == 'en'
                        ? 'Reset'
                        : isTamil
                            ? 'மீண்டும் அமை'
                            : 'නැවත සකසන්න'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF0D8B6F),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  if (!_isSuccess)
                    ElevatedButton(
                      onPressed: _checkOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D8B6F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                          widget.languageCode == 'en'
                              ? 'Check Answer'
                              : isTamil
                                  ? 'விடையைச் சரிபார்க்கவும்'
                                  : 'පිළිතුර පරීක්ෂා කරන්න',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
