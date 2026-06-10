import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../screens/mission_screen.dart';

class ListeningMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;

  const ListeningMissionWidget({Key? key, required this.mission, required this.onProgress}) : super(key: key);

  @override
  ConsumerState<ListeningMissionWidget> createState() => _ListeningMissionWidgetState();
}

class _ListeningMissionWidgetState extends ConsumerState<ListeningMissionWidget> {
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isPlaying = false;
  late int _correctAnswerIndex;
  bool? _isCorrectAnswerChosen;
  bool _isRoundTwo = false;
  late List<IconData> _options;
  List<String>? _optionImages;
  late String _spokenWord;
  late String _instruction;

  @override
  void initState() {
    super.initState();
    _initTts();
    
    if (widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET') {
      _spokenWord = "ට්‍රිං ට්‍රිං... පාසල් සීනුව නාද වේ."; // Bell sound simulation
      _options = [
        Icons.notifications_active_rounded,
        Icons.edit_rounded,
        Icons.menu_book_rounded,
      ];
      _correctAnswerIndex = 0;
      _instruction = "අහන්න.\nහරි එක තෝරන්න.";
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _spokenWord = "කුකුළ... කුකුගු කහනාවේ."; // Rooster simulation
      _options = [Icons.pets, Icons.pets, Icons.pets]; // Fallback
      _optionImages = [
        'assets/images/cow_real.png',
        'assets/images/rooster_real.png',
        'assets/images/dog_real.png'
      ];
      _correctAnswerIndex = 1; // Rooster
      _instruction = "ගමේ ශබ්දය අහලා\nහරි පින්තූරය තෝරන්න.";
    } else {
      _spokenWord = "දොර";
      _options = [
        Icons.kitchen_rounded,
        Icons.door_front_door_rounded,
        Icons.chair_rounded,
      ];
      _correctAnswerIndex = 1;
      _instruction = "ශබ්දය අහලා හරි පින්තූරය තෝරන්න.";
    }
  }

  void _initTts() async {
    await _flutterTts.setLanguage("si-LK");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _playSound() async {
    setState(() => _isPlaying = true);
    
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    if (isSchool) {
      final audioService = ref.read(audioPlaybackProvider);
      await audioService.playAssetAudio('audio/school_bell.wav');
      await Future.delayed(const Duration(seconds: 1));
    } else if (isVillage) {
      final audioService = ref.read(audioPlaybackProvider);
      if (!_isRoundTwo) {
        await audioService.playAssetAudio('audio/rooster.mp3');
      } else {
        await audioService.playAssetAudio('audio/cow.mp3');
      }
      await Future.delayed(const Duration(seconds: 2));
    } else {
      await _flutterTts.speak(_spokenWord);
    }
    
    if (mounted) setState(() => _isPlaying = false);
  }

  void _onOptionSelected(int index) {
    setState(() {
      _isCorrectAnswerChosen = index == _correctAnswerIndex;
    });

    if (index == _correctAnswerIndex) {
      if (widget.mission.themeId == 'THEME_VILLAGE' && !_isRoundTwo) {
        widget.onProgress(0.5);
      } else {
        widget.onProgress(1.0);
      }
      Future.delayed(const Duration(milliseconds: 500), () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () {
              ref.read(audioPlaybackProvider).stop();
              if (widget.mission.themeId == 'THEME_VILLAGE' && !_isRoundTwo) {
                setState(() {
                  _isRoundTwo = true;
                  _isCorrectAnswerChosen = null;
                  _spokenWord = "මු... මු... එළදෙනගේ හඬ ඇසේ."; // Cow sound simulation
                  _correctAnswerIndex = 0; // Cow
                });
              } else {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_004'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'finding_game';
                  
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                );
              }
            },
          ),
        );
      });
    } else {
      showDialog(
        context: context,
        builder: (_) => FeedbackPopup(
          isSuccess: false,
          onAction: () {
            ref.read(audioPlaybackProvider).stop();
            setState(() {
              _isCorrectAnswerChosen = null;
            });
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    return Container(
      decoration: BoxDecoration(
        gradient: isVillage ? LinearGradient(
          colors: [Colors.green.shade900, Colors.teal.shade800, Colors.green.shade700],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : isSchool ? LinearGradient(
          colors: [Colors.blue.shade900, Colors.teal.shade900],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : null,
        color: (!isVillage && !isSchool) ? const Color(0xFFE1F5FE) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: isSchool ? Colors.white.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: isSchool ? [
                BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 20)
              ] : const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
              border: Border.all(color: isSchool ? Colors.cyanAccent : Colors.lightBlue.shade300, width: 3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hearing_rounded, color: isSchool ? Colors.cyanAccent : Colors.lightBlue, size: 32),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    _instruction,
                    style: TextStyle(
                      fontSize: 26, 
                      fontWeight: FontWeight.w900, 
                      color: isSchool ? Colors.white : Colors.blueAccent,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          GestureDetector(
            onTap: _playSound,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: _isPlaying ? (isSchool ? Colors.tealAccent : Colors.blue.shade300) : (isSchool ? Colors.cyan : Colors.blue.shade500),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isSchool ? Colors.cyanAccent : Colors.blue).withOpacity(0.4),
                    blurRadius: _isPlaying ? 30 : 15,
                    spreadRadius: _isPlaying ? 10 : 0,
                    offset: const Offset(0, 8),
                  )
                ],
                border: Border.all(color: Colors.white, width: 6),
              ),
              child: Icon(
                _isPlaying ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                color: isSchool && _isPlaying ? Colors.teal.shade900 : Colors.white,
                size: 80,
              ),
            ),
          ),
          
          const SizedBox(height: 60),
          
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (index) {
                  final isSelected = _isCorrectAnswerChosen != null && index == _correctAnswerIndex && _isCorrectAnswerChosen!;
                  
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: GestureDetector(
                        onTap: () => _onOptionSelected(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? (isSchool ? Colors.tealAccent : Colors.green.shade100) : (isSchool ? Colors.white.withOpacity(0.1) : Colors.white),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isSelected ? Colors.green : (isSchool ? Colors.cyanAccent.withOpacity(0.5) : Colors.blue.shade200), 
                              width: isSelected ? 4 : 2,
                            ),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                          ),
                          child: _optionImages != null 
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Image.asset(
                                    _optionImages![index],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            : FittedBox(
                                child: Icon(
                                  _options[index],
                                  color: isSelected ? (isSchool ? Colors.teal.shade900 : Colors.green) : (isSchool ? Colors.cyanAccent : Colors.blueGrey.shade600),
                                ),
                              ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    ref.read(audioPlaybackProvider).stop();
    super.dispose();
  }
}
