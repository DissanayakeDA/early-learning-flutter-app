import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import '../../themes/presentation/screens/fairy_guide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../screens/mission_screen.dart';

class ListeningMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const ListeningMissionWidget({Key? key, required this.mission, required this.onProgress, this.onError}) : super(key: key);

  @override
  ConsumerState<ListeningMissionWidget> createState() => _ListeningMissionWidgetState();
}

class _ListeningMissionWidgetState extends ConsumerState<ListeningMissionWidget> {
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isPlaying = false;
  late int _correctAnswerIndex;
  bool? _isCorrectAnswerChosen;
  bool _isRoundTwo = false;
  bool _showFairyRound2 = false;
  StreamSubscription? _audioSub;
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
      _optionImages = [
        'assets/images/real_school_bell.png',
        'assets/images/pencil_item.png',
        'assets/images/books_item.png',
      ];
      _correctAnswerIndex = 0;
      _instruction = "පාසලේදී හොඳට අහෙන ශබ්දයක් අඳුරාගන්න. වාදනය කරලා හොඳට අහලා බලන්න.";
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
      _spokenWord = "අල්මාරිය";
      _options = [
        Icons.kitchen_rounded,
        Icons.door_front_door_rounded,
        Icons.chair_rounded,
      ];
      _optionImages = [
        'assets/images/home_listen_wardrobe.png',
        'assets/images/home_listen_door.png',
        'assets/images/home_listen_sofa.png',
      ];
      _correctAnswerIndex = 0;
      _instruction = "දැන් හොඳට කන් දීගෙන ඉන්න ඕනේ හරිද? හොඳට අහන් ඉඳලා හරිම උත්තරය පහළින් තෝරන්න.";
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
      await Future.delayed(const Duration(seconds: 1));
    } else {
      final audioService = ref.read(audioPlaybackProvider);
      await audioService.playAssetAudio('audio/almariya.mp3');
      await Future.delayed(const Duration(seconds: 3));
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
                  _showFairyRound2 = true;
                });
                ref.read(audioPlaybackProvider).playAssetAudio('audio/fairy_village_round2.mp3');
                _audioSub?.cancel();
                _audioSub = ref.read(audioPlaybackProvider).onPlayerComplete.listen((_) {
                  if (mounted && _showFairyRound2) {
                    setState(() { _showFairyRound2 = false; });
                  }
                });
                Future.delayed(const Duration(seconds: 4), () {
                  if (mounted && _showFairyRound2) {
                    setState(() { _showFairyRound2 = false; });
                  }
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
      ref.read(audioPlaybackProvider).stop();
      setState(() {
        _isCorrectAnswerChosen = null;
      });
      widget.onError?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    return Container(
      decoration: BoxDecoration(
        image: isSchool ? const DecorationImage(
          image: AssetImage('assets/images/school_listen_bg.png'),
          fit: BoxFit.cover,
        ) : (!isVillage) ? const DecorationImage(
          image: AssetImage('assets/images/simple_home_bg.png'),
          fit: BoxFit.cover,
        ) : null,
        gradient: isVillage ? LinearGradient(
          colors: [Colors.green.shade900, Colors.teal.shade800, Colors.green.shade700],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ) : null,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: _isPlaying ? null : _playSound,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(_isPlaying),
                    tween: Tween(begin: 0.0, end: _isPlaying ? 1.0 : 0.0),
                    duration: Duration(milliseconds: _isPlaying ? 3000 : 300),
                    builder: (context, value, child) {
                      final double pulsate = 1.0 + (math.sin(value * math.pi * 6) * 0.08);
                      final double glowRadius = 20.0 + (value * 30.0);
                      return Transform.scale(
                        scale: pulsate,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_isPlaying)
                              Container(
                                width: 160,
                                height: 160,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.cyanAccent.withOpacity(0.4 * value),
                                      blurRadius: glowRadius,
                                      spreadRadius: 10 * value,
                                    )
                                  ],
                                ),
                              ),
                            Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _isPlaying
                                      ? (isSchool 
                                          ? [const Color(0xFFFFEB3B), const Color(0xFFFFB300)] // Shining brass school bell
                                          : [const Color(0xFFFFB74D), const Color(0xFFE65100)]) // Warm golden-orange for Home when playing
                                      : (isSchool 
                                          ? [const Color(0xFFFFC107), const Color(0xFFFF8F00)] // School bell brass idle
                                          : (isVillage 
                                              ? [Colors.orangeAccent, Colors.deepOrange]
                                              : [const Color(0xFFD7CCC8), const Color(0xFF8D6E63)])), // Cozy wood/grey for Home when idle
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: _isPlaying
                                        ? (isSchool 
                                            ? const Color(0xFFFFB300).withOpacity(0.6 + (value * 0.4)) // Ringing school bell glow
                                            : const Color(0xFFE65100).withOpacity(0.6 + (value * 0.4))) // Pulse orange glow for Home
                                        : (isSchool 
                                            ? const Color(0xFFFFA000).withOpacity(0.4) 
                                            : (isVillage 
                                                ? Colors.deepOrange.withOpacity(0.6)
                                                : const Color(0xFF5D4037).withOpacity(0.35))),
                                    blurRadius: 15 + (value * 25),
                                    spreadRadius: 5 + (value * 12),
                                    offset: const Offset(0, 5),
                                  )
                                ],
                                border: Border.all(
                                  color: (isSchool || isVillage) ? Colors.white : const Color(0xFFFFD54F), // Gold bezel for Home, white for school
                                  width: 5 + (value * 3),
                                ),
                              ),
                              child: Icon(
                                isSchool
                                    ? (_isPlaying ? Icons.notifications_active_rounded : Icons.notifications_rounded) // Ringing bell icon for School
                                    : (_isPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_rounded),
                                color: Colors.white,
                                size: 64,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
                            child: AnimatedScale(
                              scale: (isSelected && (isSchool || (!isVillage))) ? 1.08 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutBack,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? (isSchool 
                                          ? const Color(0xFFE0F7FA) // School blue notebook cover
                                          : (isVillage ? Colors.green.shade100 : Colors.amber.shade100)) // Cozy warm highlight for Home
                                      : (isSchool ? Colors.white.withOpacity(0.9) : Colors.white),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isSelected 
                                      ? (isSchool ? const Color(0xFF0288D1) : (isVillage ? Colors.green : const Color(0xFFFFD54F))) // Blue cover highlight for School
                                      : (isSchool 
                                          ? const Color(0xFF00796B) // Ruled line cover accent
                                          : (isVillage 
                                              ? Colors.blueGrey.shade700
                                              : const Color(0xFF8D6E63))), // Wooden frame border for unselected Home item
                                    width: isSelected ? 4 : 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSchool 
                                          ? (isSelected ? const Color(0xFF0288D1).withOpacity(0.4) : Colors.black12)
                                          : (isVillage 
                                              ? Colors.blueGrey.withOpacity(0.2)
                                              : (isSelected 
                                                  ? const Color(0xFFFFB74D).withOpacity(0.4) 
                                                  : const Color(0xFF8D6E63).withOpacity(0.15))), 
                                      blurRadius: 10, 
                                      offset: const Offset(0, 4)
                                    )
                                  ],
                                ),
                                child: (_optionImages != null && _optionImages![index].isNotEmpty)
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
                                  : AspectRatio(
                                      aspectRatio: 1,
                                      child: Icon(
                                        _options[index],
                                        color: isSelected ? (isSchool ? Colors.teal.shade900 : Colors.green) : (isSchool ? Colors.cyanAccent : Colors.blueGrey.shade600),
                                        size: 48,
                                      ),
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
          ),
          if (_showFairyRound2)
            const Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: IgnorePointer(
                  child: FairyGuide(),
                ),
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
