import 'package:flutter/material.dart';

class ScenarioGameWidget extends StatefulWidget {
  final Map<String, dynamic> gameData;
  final String languageCode;
  final VoidCallback onCompleted;

  const ScenarioGameWidget({
    required this.gameData,
    required this.onCompleted,
    this.languageCode = 'si',
    super.key,
  });

  @override
  State<ScenarioGameWidget> createState() => _ScenarioGameWidgetState();
}

class _ScenarioGameWidgetState extends State<ScenarioGameWidget> {
  String? _selectedChoiceId;
  bool _answeredCorrectly = false;
  String? _feedback;
  late String _resolvedQuestion;
  late List<Map<String, dynamic>> _resolvedChoices;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  @override
  void didUpdateWidget(covariant ScenarioGameWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.languageCode != oldWidget.languageCode ||
        widget.gameData != oldWidget.gameData) {
      _initializeGame();
    }
  }

  void _initializeGame() {
    _selectedChoiceId = null;
    _answeredCorrectly = false;
    _feedback = null;

    final originalQuestion = widget.gameData['question'] as String;
    final originalChoices =
        List<Map<String, dynamic>>.from(widget.gameData['choices']);

    if (widget.languageCode == 'ta' && widget.gameData['tamil'] != null) {
      final tamilData = widget.gameData['tamil'] as Map<String, dynamic>;
      _resolvedQuestion = tamilData['question'] as String? ?? originalQuestion;

      final resolved = <Map<String, dynamic>>[];
      if (tamilData['choices'] != null) {
        final tamilChoices =
            List<Map<String, dynamic>>.from(tamilData['choices']);
        for (final orig in originalChoices) {
          final tam = tamilChoices.firstWhere(
            (c) => c['id'] == orig['id'],
            orElse: () => <String, dynamic>{},
          );
          resolved.add({
            ...orig,
            'text': tam['text'] ?? orig['text'],
            'feedback': tam['feedback'] ?? orig['feedback'],
          });
        }
      } else {
        resolved.addAll(originalChoices);
      }
      _resolvedChoices = resolved;
    } else if (widget.languageCode == 'en' && widget.gameData['english'] != null) {
      final englishData = widget.gameData['english'] as Map<String, dynamic>;
      _resolvedQuestion = englishData['question'] as String? ?? originalQuestion;

      final resolved = <Map<String, dynamic>>[];
      if (englishData['choices'] != null) {
        final englishChoices =
            List<Map<String, dynamic>>.from(englishData['choices']);
        for (final orig in originalChoices) {
          final eng = englishChoices.firstWhere(
            (c) => c['id'] == orig['id'],
            orElse: () => <String, dynamic>{},
          );
          resolved.add({
            ...orig,
            'text': eng['text'] ?? orig['text'],
            'feedback': eng['feedback'] ?? orig['feedback'],
          });
        }
      } else {
        resolved.addAll(originalChoices);
      }
      _resolvedChoices = resolved;
    } else {
      _resolvedQuestion = originalQuestion;
      _resolvedChoices = originalChoices;
    }
  }

  void _handleChoice(Map<String, dynamic> choice) {
    if (_answeredCorrectly) return;

    setState(() {
      _selectedChoiceId = choice['id'];
      _answeredCorrectly = choice['isCorrect'] as bool;
      _feedback = choice['feedback'] as String;
    });

    if (_answeredCorrectly) {
      Future.delayed(const Duration(milliseconds: 2000), () {
        widget.onCompleted();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final choices = _resolvedChoices;
    final question = _resolvedQuestion;
    final mainEmoji = widget.gameData['emoji'] as String? ?? '❓';

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Question card
              Card(
                color: Colors.white,
                elevation: 3,
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        mainEmoji,
                        style: const TextStyle(fontSize: 60),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        question,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Choices list
              Expanded(
                child: ListView.builder(
                  itemCount: choices.length,
                  itemBuilder: (context, index) {
                    final choice = choices[index];
                    final isSelected = _selectedChoiceId == choice['id'];
                    final isCorrect = choice['isCorrect'] as bool;

                    Color btnColor = Colors.white;
                    Color textColor = Colors.black87;
                    BorderSide borderSide =
                        BorderSide(color: Colors.grey.shade300, width: 2);

                    if (isSelected) {
                      if (isCorrect) {
                        btnColor = const Color(0xFFC8E6C9);
                        textColor = const Color(0xFF1B5E20);
                        borderSide =
                            const BorderSide(color: Colors.green, width: 2.5);
                      } else {
                        btnColor = const Color(0xFFFFCDD2);
                        textColor = const Color(0xFFB71C1C);
                        borderSide =
                            const BorderSide(color: Colors.red, width: 2.5);
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: ElevatedButton(
                        onPressed: () => _handleChoice(choice),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: btnColor,
                          foregroundColor: textColor,
                          elevation: isSelected ? 4 : 1,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: borderSide,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                choice['text'] as String,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: isCorrect
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Feedback message
              if (_feedback != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _answeredCorrectly
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _answeredCorrectly
                          ? Colors.green.shade300
                          : Colors.red.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _answeredCorrectly ? '🧚‍♂️' : '👩‍🏫',
                        style: const TextStyle(fontSize: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _feedback!,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _answeredCorrectly
                                ? Colors.green.shade900
                                : Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
