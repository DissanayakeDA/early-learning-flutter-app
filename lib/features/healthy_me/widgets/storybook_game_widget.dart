import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class StorybookGameWidget extends StatefulWidget {
  final Map<String, dynamic> gameData;
  final VoidCallback onCompleted;

  const StorybookGameWidget({
    required this.gameData,
    required this.onCompleted,
    super.key,
  });

  @override
  State<StorybookGameWidget> createState() => _StorybookGameWidgetState();
}

class _StorybookGameWidgetState extends State<StorybookGameWidget> {
  int _currentPageIndex = 0;
  bool _isPlayingAudio = false;
  double _audioProgress = 0.0;
  Timer? _audioTimer;
  Timer? _idleTimer;
  late FlutterTts _flutterTts;

  // Question/Interaction States
  int? _selectedChoiceIndex;
  bool? _isCorrectChoice;
  String _feedbackText = '';

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    _flutterTts = FlutterTts();
    
    try {
      bool isSinhalaAvailable = await _flutterTts.isLanguageAvailable("si-LK");
      if (isSinhalaAvailable) {
        await _flutterTts.setLanguage("si-LK");
      } else {
        await _flutterTts.setLanguage("si");
      }
    } catch (e) {
      debugPrint("TTS Language Setup Error: $e");
    }

    await _flutterTts.setSpeechRate(0.40); // Slightly faster slow-rate to prevent engine time-stretching crackle/stutter
    await _flutterTts.setPitch(1.0); // Natural pleasant soft voice
    await _flutterTts.setVolume(1.0);

    _flutterTts.setStartHandler(() {
      setState(() {
        _isPlayingAudio = true;
      });
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isPlayingAudio = false;
        _audioProgress = 1.0;
        _stopAudioTimer();
      });
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _isPlayingAudio = false;
        _stopAudioTimer();
      });
      debugPrint("TTS error: $msg");
    });

    _flutterTts.setPauseHandler(() {
      setState(() {
        _isPlayingAudio = false;
      });
    });
  }

  @override
  void dispose() {
    _stopAudioTimer();
    _cancelIdleTimer();
    _flutterTts.stop();
    super.dispose();
  }

  void _startAudioTimer(String text) {
    _audioTimer?.cancel();
    final wordCount = text.split(RegExp(r'\s+')).length;
    // Assume each Sinhala word takes about 0.65 seconds at 0.40 speed rate
    final double estimatedSeconds = (wordCount * 0.65).clamp(2.5, 25.0);
    const intervalMs = 100;
    final totalSteps = (estimatedSeconds * 1000) / intervalMs;
    final increment = 1.0 / totalSteps;

    _audioTimer = Timer.periodic(const Duration(milliseconds: intervalMs), (timer) {
      setState(() {
        if (_audioProgress < 1.0) {
          _audioProgress += increment;
          if (_audioProgress >= 1.0) {
            _audioProgress = 1.0;
          }
        }
      });
    });
  }

  void _stopAudioTimer() {
    _audioTimer?.cancel();
    _audioTimer = null;
  }

  void _togglePlayPause() async {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final pageText = pages[_currentPageIndex]['text'] as String? ?? '';

    if (_isPlayingAudio) {
      await _flutterTts.stop();
      _stopAudioTimer();
      setState(() {
        _isPlayingAudio = false;
      });
    } else {
      if (_audioProgress >= 1.0) {
        setState(() {
          _audioProgress = 0.0;
        });
      }
      await _flutterTts.stop(); // Stop any active speak sessions
      await Future.delayed(const Duration(milliseconds: 100)); // Small delay to let native audio channel stabilize
      _startAudioTimer(pageText);
      await _flutterTts.speak(pageText);
      setState(() {
        _isPlayingAudio = true;
      });
    }
  }

  void _startIdleTimer() {
    _cancelIdleTimer();
    _idleTimer = Timer(const Duration(seconds: 60), () async {
      final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
      if (mounted && _currentPageIndex == pages.length - 1 && _isCorrectChoice != true) {
        await _flutterTts.stop();
        _stopAudioTimer();
        
        // Speak help prompt
        await _flutterTts.speak("පැටියෝ, ඔයාට අමතකද මේක? අපි ආයෙත් මුල් කතාව අහමුද?");
        
        if (mounted) {
          _showHelpDialog();
        }
      }
    });
  }

  void _cancelIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            '💡 උදව්වක් අවශ්‍යද?',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D8B6F)),
          ),
          content: const Text(
            'පැටියෝ, ඔයාට මේ ප්‍රශ්නයට උත්තරය අමතකද? අපි ආයෙත් මුල් කතාව කියවමුද?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _flutterTts.stop();
                Navigator.of(context).pop();
                _startIdleTimer(); // Restart timer
              },
              child: const Text(
                'මම උත්තර දෙන්නම්',
                style: TextStyle(color: Color(0xFF0D8B6F), fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _flutterTts.stop();
                Navigator.of(context).pop();
                _goToStartPage();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D8B6F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'ඔව්, කතාව කියවමු 📖',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _goToStartPage() async {
    _cancelIdleTimer();
    await _flutterTts.stop();
    _stopAudioTimer();
    setState(() {
      _currentPageIndex = 0;
      _isPlayingAudio = false;
      _audioProgress = 0.0;
      _selectedChoiceIndex = null;
      _isCorrectChoice = null;
      _feedbackText = '';
    });
    
    // Auto-speak page 1 text
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final pageText = pages[0]['text'] as String? ?? '';
    await Future.delayed(const Duration(milliseconds: 300));
    _startAudioTimer(pageText);
    await _flutterTts.speak(pageText);
    setState(() {
      _isPlayingAudio = true;
    });
  }

  void _selectChoice(int index, Map<String, dynamic> choice) async {
    await _flutterTts.stop();
    _stopAudioTimer();
    _cancelIdleTimer();
    setState(() {
      _selectedChoiceIndex = index;
      _isCorrectChoice = choice['isCorrect'] as bool? ?? false;
      _feedbackText = choice['feedback'] as String? ?? '';
      _isPlayingAudio = false;
      _audioProgress = 1.0; // Mark progress as complete once tapped
    });
    // Speak choice feedback with a tiny delay to let previous stop finalize
    await Future.delayed(const Duration(milliseconds: 100));
    await _flutterTts.speak(_feedbackText);

    // If incorrect, start a new 1-minute timer!
    if (_isCorrectChoice == false) {
      _startIdleTimer();
    }
  }

  void _changePage(int direction) async {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final newIndex = _currentPageIndex + direction;

    if (newIndex >= 0 && newIndex < pages.length) {
      await _flutterTts.stop();
      _stopAudioTimer();
      _cancelIdleTimer();
      setState(() {
        _currentPageIndex = newIndex;
        _isPlayingAudio = false;
        _audioProgress = 0.0;
        _selectedChoiceIndex = null;
        _isCorrectChoice = null;
        _feedbackText = '';
      });

      // Speak question and start timer if entering quiz slide
      final nextPage = pages[newIndex];
      if (nextPage['choices'] != null) {
        final String questionText = nextPage['text'] as String? ?? '';
        await Future.delayed(const Duration(milliseconds: 300));
        await _flutterTts.speak(questionText);
        _startIdleTimer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final currentPage = pages[_currentPageIndex];
    final pageEmoji = currentPage['emoji'] as String? ?? '📖';
    final pageText = currentPage['text'] as String? ?? '';
    final isLastPage = _currentPageIndex == pages.length - 1;

    final hasChoices = currentPage['choices'] != null;
    final choices = hasChoices ? List<Map<String, dynamic>>.from(currentPage['choices']) : [];
    final canGoNext = !hasChoices || (_isCorrectChoice == true);

    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    // Illustration Container
    final illustrationContainer = Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBE7), // Soft lime-yellow background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4E157), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        pageEmoji,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: isLandscape ? 64 : (hasChoices ? 64 : 96)),
      ),
    );

    // Audio Narration Player
    final audioPlayerContainer = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Row(
        children: [
          // Play/Pause circular button
          GestureDetector(
            onTap: _togglePlayPause,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFF0D8B6F),
              child: Icon(
                _isPlayingAudio ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Audio seekbar
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF0D8B6F),
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: const Color(0xFF0D8B6F),
              ),
              child: Slider(
                value: _audioProgress,
                onChanged: (val) {
                  setState(() {
                    _audioProgress = val;
                    if (_audioProgress < 1.0 && _isPlayingAudio) {
                      _startAudioTimer(pageText);
                    } else if (_audioProgress >= 1.0) {
                      _isPlayingAudio = false;
                      _stopAudioTimer();
                    }
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Audio speaker icon
          Icon(
            Icons.volume_up_rounded,
            color: Colors.grey.shade600,
            size: 22,
          ),
        ],
      ),
    );

    // Story Text Container
    final storyTextContainer = SingleChildScrollView(
      child: Text(
        pageText,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF5D4037), // Soft friendly brown text
          height: 1.5,
        ),
      ),
    );

    // Question Header
    final questionHeader = Text(
      pageText,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0D8B6F), // Prominent green theme question
        height: 1.3,
      ),
    );

    // Choices List Widget
    final choicesWidget = ListView.builder(
      shrinkWrap: true,
      physics: isLandscape ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
      itemCount: choices.length,
      itemBuilder: (context, index) {
        final choice = choices[index];
        final isSelected = _selectedChoiceIndex == index;
        Color cardColor = Colors.white;
        Color borderColor = Colors.grey.shade300;
        Widget leadingIcon = Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade400, width: 2),
          ),
        );

        if (isSelected) {
          if (choice['isCorrect'] == true) {
            cardColor = const Color(0xFFE8F5E9); // Light green
            borderColor = Colors.green.shade600;
            leadingIcon = Icon(Icons.check_circle_rounded, color: Colors.green.shade700, size: 24);
          } else {
            cardColor = const Color(0xFFFFEBEE); // Light red
            borderColor = Colors.red.shade600;
            leadingIcon = Icon(Icons.cancel_rounded, color: Colors.red.shade700, size: 24);
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: isSelected ? 3 : 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _selectChoice(index, choice),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  leadingIcon,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      choice['text'] as String? ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? (choice['isCorrect'] == true ? Colors.green.shade800 : Colors.red.shade800)
                            : const Color(0xFF5D4037),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    // Feedback Container Widget
    final feedbackWidget = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isCorrectChoice == true ? const Color(0xFFE0F2F1) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isCorrectChoice == true ? const Color(0xFF80CBC4) : const Color(0xFFFFCC80),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Text(
            _isCorrectChoice == true ? '🎉' : '💡',
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _feedbackText,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: _isCorrectChoice == true ? const Color(0xFF004D40) : const Color(0xFFE65100),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          // Storybook Page Card
          Expanded(
            child: Card(
              color: Colors.white,
              elevation: 4,
              shadowColor: const Color(0xFF0D8B6F).withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: Color(0xFFE0F2F1), width: 3),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: isLandscape
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left side: Illustration
                          Expanded(
                            flex: 3,
                            child: illustrationContainer,
                          ),
                          const SizedBox(width: 16),
                          // Right side: Controls/Text
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!hasChoices) ...[
                                  audioPlayerContainer,
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: storyTextContainer,
                                  ),
                                ] else ...[
                                  questionHeader,
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: choicesWidget,
                                    ),
                                  ),
                                  if (_selectedChoiceIndex != null) ...[
                                    const SizedBox(height: 8),
                                    feedbackWidget,
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(
                            flex: hasChoices ? 2 : 4,
                            child: illustrationContainer,
                          ),
                          const SizedBox(height: 16),
                          if (!hasChoices) ...[
                            audioPlayerContainer,
                            const SizedBox(height: 16),
                            Expanded(
                              flex: 3,
                              child: storyTextContainer,
                            ),
                          ] else ...[
                            questionHeader,
                            const SizedBox(height: 12),
                            Expanded(
                              flex: 5,
                              child: choicesWidget,
                            ),
                            if (_selectedChoiceIndex != null) ...[
                              const SizedBox(height: 12),
                              feedbackWidget,
                            ],
                          ],
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Storybook Navigation Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              ElevatedButton(
                onPressed: _currentPageIndex > 0 ? () => _changePage(-1) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0D8B6F),
                  disabledBackgroundColor: Colors.grey.shade200,
                  disabledForegroundColor: Colors.grey.shade400,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: _currentPageIndex > 0 ? const Color(0xFF0D8B6F) : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 20),
                    SizedBox(width: 4),
                    Text('පෙර පිටුව', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // Page counter badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFB2DFDB), width: 1.5),
                ),
                child: Text(
                  'පිටුව ${_currentPageIndex + 1} / ${pages.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                    fontSize: 14,
                  ),
                ),
              ),

              // Next/Finish Button
              ElevatedButton(
                onPressed: canGoNext
                    ? () {
                        if (isLastPage) {
                          widget.onCompleted();
                        } else {
                          _changePage(1);
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D8B6F),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade500,
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      isLastPage ? 'අවසන්' : 'මීළඟ පිටුව',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isLastPage ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
