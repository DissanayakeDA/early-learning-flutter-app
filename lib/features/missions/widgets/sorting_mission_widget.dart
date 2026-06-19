import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

class SortingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SortingMissionWidget({super.key, required this.mission, required this.onProgress, this.onError});

  @override
  State<SortingMissionWidget> createState() => _SortingMissionWidgetState();
}

class _SortingMissionWidgetState extends State<SortingMissionWidget> {
  late Map<String, String> _items;
  late Map<String, String> _itemEmojis;
  late Map<String, String> _itemImages;
  late Map<String, String> _targetLabels;
  late Map<String, String> _targetImages;
  late Map<String, IconData> _targetIcons;
  late List<String> _remainingItems;
  late String _instructionText;
  late String _audioPromptPath;

  int _correctPlacements = 0;
  final AudioPlayer _sfxPlayer = AudioPlayer();
  late Map<String, bool> _correctPlacementsMap;
  String _lastPlacedAnimal = '';
  String _scaleDroppedSide = 'none';
  int _scaleTriggerCounter = 0;

  @override
  void dispose() {
    _sfxPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _correctPlacementsMap = {
      'pencilcase': false,
      'bag': false,
      'board': false,
      'desk': false,
      'animals': false,
      'nature': false,
      'home': false,
    };
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';

    // Set instruction text and audio per theme
    _instructionText = 'ගැලපෙන දේවල් ගැලපෙන තැනට දාමු, ඇදගෙන ගිහින් තෝරන්න.';
    
    if (isSchool) {
      _audioPromptPath = 'audio/fairy_sort_school.mp3';
    } else if (isVillage) {
      _audioPromptPath = 'audio/fairy_sort_village.mp3';
    } else if (isMarket) {
      _audioPromptPath = 'audio/fairy_sort_market.mp3';
    } else {
      _audioPromptPath = 'audio/fairy_sort_home.mp3';
    }

    if (isSchool) {
      _items = {
        'pencil': 'pencilcase',
        'book': 'bag',
        'chalk': 'board',
        'student': 'desk',
      };
      _itemEmojis = {
        'pencil': '✏️',
        'book': '📚',
        'chalk': '🖌️',
        'student': '🧑‍🎓',
      };
      _itemImages = {
        'chalk': 'assets/images/chalk_large.png',
        'student': 'assets/images/boy_studying.png',
      };
      _targetLabels = {
        'pencilcase': 'පෙන්සල් පෙට්ටිය',
        'bag': 'පොත් බෑගය',
        'board': 'කලු ලෑල්ල',
        'desk': 'මේසය',
      };
      _targetIcons = {};

      _targetImages = {
        'pencilcase': 'assets/images/pencil_case_real.png',
        'bag': 'assets/images/school_bag_real.png',
        'board': 'assets/images/blackboard_real.png',
        'desk': 'assets/images/empty_desk_with_books.png',
      };
    } else if (isMarket) {
      _items = {
        'apple': 'fruit_basket',
        'banana': 'fruit_basket',
        'mango': 'fruit_basket',
        'carrot': 'veg_basket',
        'pumpkin': 'veg_basket',
        'cabbage': 'veg_basket',
      };
      _itemEmojis = {
        'apple': '🍎',
        'banana': '🍌',
        'mango': '🥭',
        'carrot': '🥕',
        'pumpkin': '🎃',
        'cabbage': '🥬',
      };
      _itemImages = {
        'apple': 'assets/images/fruit_apple.png',
        'banana': 'assets/images/fruit_banana.png',
        'mango': 'assets/images/fruit_mango.png',
        'carrot': 'assets/images/veg_carrot.png',
        'pumpkin': 'assets/images/veg_pumpkin.png',
        'cabbage': 'assets/images/veg_cabbage.png',
      };
      _targetLabels = {
        'fruit_basket': 'පළතුරු කූඩය',
        'veg_basket': 'එළවළු කූඩය',
      };
      _targetImages = {
        'fruit_basket': 'assets/images/target_fruit_basket.png',
        'veg_basket': 'assets/images/target_veg_basket.png',
      };
      _targetIcons = {};

    } else if (isVillage) {
      _items = {
        'cow': 'animals',
        'tree': 'nature',
        'house': 'home',
        'flower': 'nature',
        'chicken': 'animals',
        'well': 'home',
      };
      _itemEmojis = {
        'cow': '🐄',
        'tree': '🌳',
        'house': '🏠',
        'flower': '🌸',
        'chicken': '🐔',
        'well': '🪣',
      };
      _itemImages = {};
      _targetLabels = {
        'animals': 'සත්තු',
        'nature': 'පරිසරය',
        'home': 'ගෙදර',
      };
      _targetImages = {};
      _targetIcons = {
        'animals': Icons.pets_rounded,
        'nature': Icons.park_rounded,
        'home': Icons.house_rounded,
      };

    } else {
      _items = {
        'apple': 'fruitbowl',
        'plate': 'table',
        'book': 'bookshelf',
        'toy': 'toybox',
      };
      _itemEmojis = {
        'apple': '🍎',
        'plate': '🍽️',
        'book': '📚',
        'toy': '🚗',
      };
      _targetLabels = {
        'fruitbowl': 'පලතුරු බඳුන',
        'table': 'කෑම මේසය',
        'bookshelf': 'පොත් රාක්කය',
        'toybox': 'සෙල්ලම් බඩු පෙට්ටිය',
      };
      _targetImages = {
        'fruitbowl': 'assets/images/target_fruitbowl.png',
        'table': 'assets/images/target_table.png',
        'bookshelf': 'assets/images/target_bookshelf.png',
        'toybox': 'assets/images/target_toybox.png',
      };
      _itemImages = {
        'apple': 'assets/images/home_sort_apple.png',
        'plate': 'assets/images/home_sort_food.png',
        'book': 'assets/images/home_sort_books.png',
        'toy': 'assets/images/home_sort_car.png',
      };
      _targetIcons = {};

    }
    
    _remainingItems = _items.keys.toList();
    _remainingItems.shuffle();
  }

  void _onItemDropped(String item, String targetId) {
    if (_items[item] == targetId) {
      setState(() {
        _correctPlacementsMap[targetId] = true;
        if (widget.mission.themeId == 'THEME_VILLAGE' && (item == 'cow' || item == 'chicken')) {
          _lastPlacedAnimal = item;
        }
        if (widget.mission.themeId == 'THEME_MARKET') {
          _scaleDroppedSide = targetId == 'fruit_basket' ? 'left' : 'right';
          _scaleTriggerCounter++;
        }
      });

      // Play sound effects for school, village, and market themes
      if (widget.mission.themeId == 'THEME_SCHOOL') {
        if (item == 'chalk' && targetId == 'board') {
          _sfxPlayer.play(AssetSource('audio/chalk_write.wav'));
        } else if (item == 'book' && targetId == 'bag') {
          _sfxPlayer.play(AssetSource('audio/zip_open.wav'));
        } else {
          _sfxPlayer.play(AssetSource('audio/tap.mp3'));
        }
      } else if (widget.mission.themeId == 'THEME_VILLAGE') {
        if (item == 'cow') {
          _sfxPlayer.play(AssetSource('audio/cow.mp3'));
        } else if (item == 'chicken') {
          _sfxPlayer.play(AssetSource('audio/rooster.mp3'));
        } else if (item == 'well') {
          _sfxPlayer.play(AssetSource('audio/water_splash.wav'));
        } else {
          _sfxPlayer.play(AssetSource('audio/tap.mp3'));
        }
      } else if (widget.mission.themeId == 'THEME_MARKET') {
        _sfxPlayer.play(AssetSource('audio/tap.mp3'));
      }

      final delay = (widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_VILLAGE' || widget.mission.themeId == 'THEME_MARKET')
          ? const Duration(milliseconds: 1500)
          : Duration.zero;

      Future.delayed(delay, () {
        if (!mounted) return;
        setState(() {
          _remainingItems.remove(item);
          _correctPlacements++;
          widget.onProgress(_correctPlacements / _items.length);
        });

        if (_correctPlacements == _items.length) {
          Future.delayed(const Duration(seconds: 1), () {
            if (!mounted) return;
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => FeedbackPopup(
                isSuccess: true,
                onAction: () {
                  // Route to next game (Listening Mission, or skip to Finding for Market)
                  final nextMission = MissionModel()
                    ..missionId = 'M_DEMO_003'
                    ..themeId = widget.mission.themeId
                    ..activityType = widget.mission.themeId == 'THEME_MARKET' ? 'finding_game' : 'listening_game';
                    
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                  );
                },
              ),
            );
          });
        }
      });
    } else {
      // Wrong placement
      widget.onError?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(isVillage ? 'assets/images/village_finding_bg.png'
              : isSchool ? 'assets/images/adventure_map_bg.png'
              : isMarket ? 'assets/images/market_counting_bg.png'
              : 'assets/images/sorting_bg_purple.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          if (isSchool)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1B5E20), Colors.black],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else if (isVillage)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade900.withValues(alpha: 0.6), Colors.teal.shade900.withValues(alpha: 0.6), Colors.black.withValues(alpha: 0.4)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else if (isMarket)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.withValues(alpha: 0.25), Colors.amberAccent.withValues(alpha: 0.15)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            )
          else
            Container(color: Colors.black.withValues(alpha: 0.3)),
          
          Column(
            children: [
              // Instruction Card with voice
              MissionInstructionCard(
                themeId: widget.mission.themeId,
                text: _instructionText,
                onPlayAudio: () => _sfxPlayer.play(AssetSource(_audioPromptPath)),
              ),
              
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: isMarket
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Left: Fruit Basket Target
                              Expanded(
                                child: DragTarget<String>(
                                  onWillAcceptWithDetails: (details) => true,
                                  onAcceptWithDetails: (details) => _onItemDropped(details.data, 'fruit_basket'),
                                  builder: (context, candidateData, rejectedData) {
                                    final isHovered = candidateData.isNotEmpty;
                                    return MarketBasketTargetWidget(
                                      targetId: 'fruit_basket',
                                      label: 'පළතුරු කූඩය',
                                      isHovered: isHovered,
                                      isPlaced: _correctPlacementsMap['fruit_basket'] ?? false,
                                      placedItems: _items.keys.where((k) => _items[k] == 'fruit_basket' && !_remainingItems.contains(k)).toList(),
                                    );
                                  },
                                ),
                              ),
                              // Middle: Weighing Scale
                              Container(
                                width: 140,
                                height: 160,
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                child: MarketWeighingScaleWidget(
                                  droppedSide: _scaleDroppedSide,
                                  triggerCounter: _scaleTriggerCounter,
                                ),
                              ),
                              // Right: Veg Basket Target
                              Expanded(
                                child: DragTarget<String>(
                                  onWillAcceptWithDetails: (details) => true,
                                  onAcceptWithDetails: (details) => _onItemDropped(details.data, 'veg_basket'),
                                  builder: (context, candidateData, rejectedData) {
                                    final isHovered = candidateData.isNotEmpty;
                                    return MarketBasketTargetWidget(
                                      targetId: 'veg_basket',
                                      label: 'එළවළු කූඩය',
                                      isHovered: isHovered,
                                      isPlaced: _correctPlacementsMap['veg_basket'] ?? false,
                                      placedItems: _items.keys.where((k) => _items[k] == 'veg_basket' && !_remainingItems.contains(k)).toList(),
                                    );
                                  },
                                ),
                              ),
                            ],
                          )
                        : GridView.count(
                            shrinkWrap: true,
                            crossAxisCount: isVillage ? 3 : 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: isVillage ? 0.9 : 1.25,
                            physics: const NeverScrollableScrollPhysics(),
                            children: _targetLabels.keys.map((targetId) {
                              return DragTarget<String>(
                                onWillAcceptWithDetails: (details) => true,
                                onAcceptWithDetails: (details) => _onItemDropped(details.data, targetId),
                                builder: (context, candidateData, rejectedData) {
                                  final isHovered = candidateData.isNotEmpty;
                                  
                                  if (isSchool) {
                                    if (targetId == 'board') {
                                      return AnimatedScale(
                                        scale: isHovered ? 1.08 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: isHovered ? Colors.yellowAccent : const Color(0xFF0D47A1).withValues(alpha: 0.8),
                                              width: isHovered ? 6 : 3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isHovered ? Colors.yellowAccent.withValues(alpha: 0.8) : const Color(0xFF0D47A1).withValues(alpha: 0.2),
                                                blurRadius: isHovered ? 20 : 10,
                                              )
                                            ],
                                          ),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(21),
                                                child: BlackboardTargetWidget(
                                                  isHovered: isHovered,
                                                  isPlaced: _correctPlacementsMap['board'] ?? false,
                                                  onPlacedAnimationComplete: () {},
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 0, left: 0, right: 0,
                                                child: ClipRRect(
                                                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(21)),
                                                  child: BackdropFilter(
                                                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                                      color: const Color(0xFF0D47A1).withValues(alpha: 0.85),
                                                      child: Text(
                                                        _targetLabels['board']!,
                                                        textAlign: TextAlign.center,
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    } else if (targetId == 'bag') {
                                      return AnimatedScale(
                                        scale: isHovered ? 1.08 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: isHovered ? Colors.yellowAccent : const Color(0xFF0D47A1).withValues(alpha: 0.8),
                                              width: isHovered ? 6 : 3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isHovered ? Colors.yellowAccent.withValues(alpha: 0.8) : const Color(0xFF0D47A1).withValues(alpha: 0.2),
                                                blurRadius: isHovered ? 20 : 10,
                                              )
                                            ],
                                          ),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(21),
                                                child: SchoolBagTargetWidget(
                                                  isHovered: isHovered && candidateData.contains('book'),
                                                  isPlaced: _correctPlacementsMap['bag'] ?? false,
                                                  onPlacedAnimationComplete: () {},
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 0, left: 0, right: 0,
                                                child: ClipRRect(
                                                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(21)),
                                                  child: BackdropFilter(
                                                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                                      color: const Color(0xFF0D47A1).withValues(alpha: 0.85),
                                                      child: Text(
                                                        _targetLabels['bag']!,
                                                        textAlign: TextAlign.center,
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                  } else if (isVillage) {
                                    if (targetId == 'animals') {
                                      return AnimatedScale(
                                        scale: isHovered ? 1.08 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: isHovered ? Colors.greenAccent.shade400 : Colors.green.shade800,
                                              width: isHovered ? 6 : 3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isHovered ? Colors.greenAccent.withValues(alpha: 0.8) : Colors.green.shade900.withValues(alpha: 0.2),
                                                blurRadius: isHovered ? 20 : 10,
                                              )
                                            ],
                                          ),
                                          child: VillageAnimalsTargetWidget(
                                            isHovered: isHovered && (candidateData.contains('cow') || candidateData.contains('chicken')),
                                            isPlaced: _correctPlacementsMap['animals'] ?? false,
                                            bouncingAnimal: _correctPlacementsMap['animals'] == true ? _lastPlacedAnimal : '',
                                          ),
                                        ),
                                      );
                                    } else if (targetId == 'home') {
                                      return AnimatedScale(
                                        scale: isHovered ? 1.08 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: isHovered ? Colors.greenAccent.shade400 : Colors.green.shade800,
                                              width: isHovered ? 6 : 3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isHovered ? Colors.greenAccent.withValues(alpha: 0.8) : Colors.green.shade900.withValues(alpha: 0.2),
                                                blurRadius: isHovered ? 20 : 10,
                                              )
                                            ],
                                          ),
                                          child: VillageHomeTargetWidget(
                                            isHovered: isHovered && candidateData.contains('well'),
                                            isPlaced: _correctPlacementsMap['home'] ?? false,
                                          ),
                                        ),
                                      );
                                    }
                                  }

                                  return AnimatedScale(
                                    scale: (isHovered && (isSchool || (!isVillage && !isMarket))) ? 1.08 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutBack,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      decoration: BoxDecoration(
                                        color: isSchool ? Colors.white.withValues(alpha: 0.1) : null,
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: isHovered 
                                              ? (isSchool ? Colors.yellowAccent : Colors.amberAccent) 
                                              : (isSchool
                                                  ? const Color(0xFF0D47A1).withValues(alpha: 0.8) // High contrast blue border
                                                  : (!isSchool && !isVillage && !isMarket 
                                                      ? const Color(0xFF8D6E63).withValues(alpha: 0.8) // Wooden frame
                                                      : Colors.purpleAccent.withValues(alpha: 0.5))), 
                                          width: isHovered ? 6 : 3,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: isHovered 
                                                ? (isSchool ? Colors.yellowAccent.withValues(alpha: 0.8) : Colors.amberAccent.withValues(alpha: 0.8)) 
                                                : (isSchool 
                                                    ? const Color(0xFF0D47A1).withValues(alpha: 0.2)
                                                    : (!isSchool && !isVillage && !isMarket 
                                                        ? const Color(0xFF5D4037).withValues(alpha: 0.25)
                                                        : Colors.black26)),
                                            blurRadius: isHovered ? 20 : 10,
                                            spreadRadius: isHovered ? 5 : 0,
                                          )
                                        ],
                                        image: (_targetImages.containsKey(targetId)) ? DecorationImage(
                                          image: AssetImage(_targetImages[targetId]!),
                                          fit: BoxFit.cover,
                                          colorFilter: (isSchool && (_correctPlacementsMap[targetId] ?? false))
                                            ? null
                                            : (isHovered 
                                                ? null 
                                                : ColorFilter.mode(Colors.black.withValues(alpha: 0.2), BlendMode.darken)),
                                        ) : null,
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          if (_targetIcons.containsKey(targetId))
                                            Icon(
                                              _targetIcons[targetId]!,
                                              size: 64,
                                              color: isVillage ? Colors.greenAccent.withValues(alpha: 0.6) : Colors.purpleAccent.withValues(alpha: 0.4),
                                            ),
                                          Positioned(
                                            bottom: 0, left: 0, right: 0,
                                            child: ClipRRect(
                                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(21)),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                                  color: isVillage 
                                                      ? Colors.green.shade900.withValues(alpha: 0.8) 
                                                      : (isSchool 
                                                          ? const Color(0xFF0D47A1).withValues(alpha: 0.85) // Blue banner for school
                                                          : (!isMarket 
                                                              ? Colors.amber.shade100.withValues(alpha: 0.9) // Cozy warm banner
                                                              : Colors.white.withValues(alpha: 0.7))),
                                                  child: Text(
                                                    _targetLabels[targetId]!,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: (isSchool || isVillage) 
                                                          ? Colors.white 
                                                          : (!isMarket 
                                                              ? Colors.brown.shade900 // Cozy brown text
                                                              : Colors.deepPurple),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                  ),
                ),
              ),
              
              // Draggable Items Area (Luminous Glass Tray / Wicker Basket Tray for Home / Desk Drawer for School)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: SafeArea(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20), // Natural padding
                      decoration: BoxDecoration(
                        color: isSchool
                            ? const Color(0xFFE0F2F1).withValues(alpha: 0.92) // Turquoise desk drawer desk tray
                            : ((!isSchool && !isVillage && !isMarket) 
                                ? const Color(0xFFFFF8E1).withValues(alpha: 0.92) // Cozy wicker basket color
                                : Colors.white.withValues(alpha: 0.85)),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                        border: Border(
                          top: BorderSide(
                            color: isSchool
                                ? const Color(0xFF00796B) // Dark turquoise border
                                : ((!isSchool && !isVillage && !isMarket)
                                    ? const Color(0xFF8D6E63) // Wooden top border
                                    : Colors.purpleAccent.withValues(alpha: 0.5)), 
                            width: 3,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSchool
                                ? const Color(0xFF004D40).withValues(alpha: 0.12)
                                : ((!isSchool && !isVillage && !isMarket)
                                    ? const Color(0xFF8D6E63).withValues(alpha: 0.15)
                                    : Colors.black12), 
                            blurRadius: 20, 
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          alignment: WrapAlignment.center,
                          children: _remainingItems.map((item) {
                            return Draggable<String>(
                              data: item,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Transform.scale(
                                  scale: 1.2,
                                  child: _buildItemWidget(item, true),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: _buildItemWidget(item, false),
                              ),
                              child: _buildItemWidget(item, false),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemWidget(String item, bool isDragging) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    bool hasImage = _itemImages.containsKey(item) && _itemImages[item]!.isNotEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(hasImage ? 0 : 4),
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDragging 
              ? (isSchool 
                  ? Colors.cyanAccent 
                  : (isVillage || isMarket ? Colors.purpleAccent : Colors.amberAccent))
              : (isSchool 
                  ? const Color(0xFF00796B) // Slate turquoise frame
                  : (isVillage || isMarket ? Colors.deepPurple.shade100 : const Color(0xFF8D6E63))), // Wooden frame color
          width: 3,
        ),
        boxShadow: isDragging 
          ? [BoxShadow(
              color: (isSchool 
                  ? Colors.cyanAccent 
                  : (isVillage || isMarket ? Colors.purpleAccent : Colors.amberAccent)).withValues(alpha: 0.8), 
              blurRadius: 15, 
              spreadRadius: 4,
            )]
          : const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: hasImage
          ? ClipOval(
              child: Image.asset(_itemImages[item]!, width: 80, height: 80, fit: BoxFit.cover),
            )
          : FittedBox(
              child: Text(
                _itemEmojis[item]!,
                style: const TextStyle(fontSize: 45),
              ),
            ),
    );
  }
}

// Drag and Drop Hand Icon Widget
class DragAndDropIcon extends StatefulWidget {
  const DragAndDropIcon({super.key});

  @override
  State<DragAndDropIcon> createState() => _DragAndDropIconState();
}

class _DragAndDropIconState extends State<DragAndDropIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
    _animation = Tween<Offset>(begin: const Offset(-0.4, 0.4), end: const Offset(0.4, -0.4)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Fade out at the end of the drop to simulate resetting
        final opacity = 1.0 - (_controller.value > 0.8 ? (_controller.value - 0.8) * 5 : 0.0);
        return Opacity(
          opacity: opacity,
          child: FractionalTranslation(
            translation: _animation.value,
            child: const Icon(Icons.touch_app_rounded, color: Colors.purple, size: 32),
          ),
        );
      },
    );
  }
}

// School theme custom interactive target widgets

class SchoolBagTargetWidget extends StatefulWidget {
  final bool isHovered;
  final bool isPlaced;
  final VoidCallback onPlacedAnimationComplete;

  const SchoolBagTargetWidget({
    super.key,
    required this.isHovered,
    required this.isPlaced,
    required this.onPlacedAnimationComplete,
  });

  @override
  State<SchoolBagTargetWidget> createState() => _SchoolBagTargetWidgetState();
}

class _SchoolBagTargetWidgetState extends State<SchoolBagTargetWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _zipAnimation;
  late Animation<double> _bookSlideAnimation;
  late Animation<double> _bookScaleAnimation;
  bool _isAnimatingDrop = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    
    _zipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );
    
    _bookSlideAnimation = Tween<double>(begin: -50.0, end: 30.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.8, curve: Curves.easeIn)),
    );
    
    _bookScaleAnimation = Tween<double>(begin: 1.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.8, curve: Curves.easeIn)),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimatingDrop = false;
        });
        widget.onPlacedAnimationComplete();
        _controller.reverse(from: 0.4);
      }
    });
  }

  @override
  void didUpdateWidget(SchoolBagTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaced && !oldWidget.isPlaced) {
      setState(() {
        _isAnimatingDrop = true;
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double zipRatio = _isAnimatingDrop 
        ? _zipAnimation.value 
        : (widget.isHovered ? 1.0 : 0.0);

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            'assets/images/school_bag_real.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            color: (widget.isHovered || widget.isPlaced) ? null : Colors.black.withValues(alpha: 0.15),
            colorBlendMode: (widget.isHovered || widget.isPlaced) ? null : BlendMode.darken,
          ),
        ),
        
        Positioned(
          top: 20,
          bottom: 20,
          child: CustomPaint(
            size: const Size(60, 90),
            painter: ZipperPainter(openRatio: zipRatio),
          ),
        ),
        
        if (_isAnimatingDrop)
          Positioned(
            top: _bookSlideAnimation.value,
            child: Transform.scale(
              scale: _bookScaleAnimation.value,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: const Text('📚', style: TextStyle(fontSize: 32)),
              ),
            ),
          ),
      ],
    );
  }
}

class ZipperPainter extends CustomPainter {
  final double openRatio;

  ZipperPainter({required this.openRatio});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow.shade700
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final teethPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 2
      ..style = PaintingStyle.fill;

    final pathLeft = Path();
    final pathRight = Path();

    pathLeft.moveTo(size.width / 2, size.height);
    pathRight.moveTo(size.width / 2, size.height);

    final double sliderY = size.height * (1.0 - openRatio);
    
    pathLeft.lineTo(size.width / 2, sliderY);
    pathRight.lineTo(size.width / 2, sliderY);

    if (openRatio > 0) {
      pathLeft.quadraticBezierTo(
        size.width / 2 - (20 * openRatio), sliderY + (size.height - sliderY) / 2,
        size.width / 2 - (25 * openRatio), 0,
      );
      pathRight.quadraticBezierTo(
        size.width / 2 + (20 * openRatio), sliderY + (size.height - sliderY) / 2,
        size.width / 2 + (25 * openRatio), 0,
      );
    } else {
      pathLeft.lineTo(size.width / 2, 0);
      pathRight.lineTo(size.width / 2, 0);
    }

    canvas.drawPath(pathLeft, paint);
    canvas.drawPath(pathRight, paint);

    if (openRatio == 0) {
      for (double y = 10; y < size.height; y += 8) {
        canvas.drawLine(Offset(size.width / 2 - 4, y), Offset(size.width / 2 + 4, y), teethPaint);
      }
    } else {
      for (double y = sliderY + 8; y < size.height; y += 8) {
        canvas.drawLine(Offset(size.width / 2 - 4, y), Offset(size.width / 2 + 4, y), teethPaint);
      }
      int steps = 10;
      for (int i = 0; i <= steps; i++) {
        double t = i / steps;
        double y = sliderY * t;
        double dx = (25 * openRatio) * (1.0 - t);
        canvas.drawCircle(Offset(size.width / 2 - dx - 3, y), 2, teethPaint);
        canvas.drawCircle(Offset(size.width / 2 + dx + 3, y), 2, teethPaint);
      }
    }

    final sliderPaint = Paint()..color = Colors.amber.shade900;
    canvas.drawRect(Rect.fromCenter(center: Offset(size.width / 2, sliderY), width: 14, height: 16), sliderPaint);
    canvas.drawCircle(Offset(size.width / 2, sliderY), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant ZipperPainter oldDelegate) => oldDelegate.openRatio != openRatio;
}

class BlackboardTargetWidget extends StatefulWidget {
  final bool isHovered;
  final bool isPlaced;
  final VoidCallback onPlacedAnimationComplete;

  const BlackboardTargetWidget({
    super.key,
    required this.isHovered,
    required this.isPlaced,
    required this.onPlacedAnimationComplete,
  });

  @override
  State<BlackboardTargetWidget> createState() => _BlackboardTargetWidgetState();
}

class _BlackboardTargetWidgetState extends State<BlackboardTargetWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _drawProgress;
  final List<Offset> _particles = [];
  final List<Offset> _particleVelocities = [];
  final math.Random _random = math.Random();
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _drawProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addListener(() {
      if (_isAnimating) {
        setState(() {
          for (int i = 0; i < _particles.length; i++) {
            _particles[i] = _particles[i] + _particleVelocities[i];
            _particleVelocities[i] = _particleVelocities[i] * 0.95 + const Offset(0, 0.1);
          }
        });
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimating = false;
          _particles.clear();
          _particleVelocities.clear();
        });
        widget.onPlacedAnimationComplete();
      }
    });
  }

  void _spawnParticles() {
    _particles.clear();
    _particleVelocities.clear();
    for (int i = 0; i < 35; i++) {
      _particles.add(const Offset(0, 0));
      double angle = _random.nextDouble() * 2 * math.pi;
      double speed = 1.5 + _random.nextDouble() * 3.5;
      _particleVelocities.add(Offset(math.cos(angle) * speed, math.sin(angle) * speed));
    }
  }

  @override
  void didUpdateWidget(BlackboardTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaced && !oldWidget.isPlaced) {
      setState(() {
        _isAnimating = true;
        _spawnParticles();
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/blackboard_real.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            color: (widget.isHovered || widget.isPlaced) ? null : Colors.black.withValues(alpha: 0.15),
            colorBlendMode: (widget.isHovered || widget.isPlaced) ? null : BlendMode.darken,
          ),
          
          if (_isAnimating || widget.isPlaced)
            Positioned.fill(
              child: CustomPaint(
                painter: BlackboardDrawingPainter(
                  drawProgress: _isAnimating ? _drawProgress.value : 1.0,
                  particles: _particles,
                  isAnimating: _isAnimating,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BlackboardDrawingPainter extends CustomPainter {
  final double drawProgress;
  final List<Offset> particles;
  final bool isAnimating;

  BlackboardDrawingPainter({
    required this.drawProgress,
    required this.particles,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 10);
    
    final chalkPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final starPath = Path();
    double radius = 24.0;
    double innerRadius = 10.0;
    int points = 5;
    
    double angleIncrement = (2 * math.pi) / (points * 2);
    
    for (int i = 0; i < points * 2; i++) {
      double r = (i % 2 == 0) ? radius : innerRadius;
      double currentAngle = (i * angleIncrement) - (math.pi / 2);
      double x = center.dx + math.cos(currentAngle) * r;
      double y = center.dy + math.sin(currentAngle) * r;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();

    final pms = starPath.computeMetrics();
    final drawPath = Path();
    for (var pm in pms) {
      double extractLength = pm.length * drawProgress;
      drawPath.addPath(pm.extractPath(0, extractLength), Offset.zero);
    }

    canvas.drawPath(drawPath, chalkPaint);
    
    if (drawProgress > 0.5) {
      double textOpacity = (drawProgress - 0.5) * 2.0;
      final textPainter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: 'අ ආ ඇ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: textOpacity * 0.9),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy + 30));
    }

    if (isAnimating && particles.isNotEmpty) {
      final dustPaint = Paint()..style = PaintingStyle.fill;
      double opacity = 1.0 - drawProgress;
      
      for (int i = 0; i < particles.length; i++) {
        dustPaint.color = Colors.white.withValues(alpha: opacity * (0.6 + 0.4 * (i % 2)));
        double pSize = 1.5 + (i % 3) * 1.0;
        canvas.drawCircle(center + particles[i], pSize, dustPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BlackboardDrawingPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress || 
           oldDelegate.particles.length != particles.length ||
           (isAnimating && particles.isNotEmpty);
  }
}

// Village theme custom interactive target widgets

class VillageAnimalsTargetWidget extends StatefulWidget {
  final bool isHovered;
  final bool isPlaced;
  final String bouncingAnimal;

  const VillageAnimalsTargetWidget({
    super.key,
    required this.isHovered,
    required this.isPlaced,
    required this.bouncingAnimal,
  });

  @override
  State<VillageAnimalsTargetWidget> createState() => _VillageAnimalsTargetWidgetState();
}

class _VillageAnimalsTargetWidgetState extends State<VillageAnimalsTargetWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;
  late Animation<double> _wiggleAnimation;
  final List<Offset> _sparkles = [];
  final math.Random _random = math.Random();
  bool _isPlayingJoy = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: -40.0).chain(CurveTween(curve: Curves.easeOutQuad)), weight: 30),
      TweenSequenceItem(tween: Tween<double>(begin: -40.0, end: 0.0).chain(CurveTween(curve: Curves.easeInQuad)), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: -15.0).chain(CurveTween(curve: Curves.easeOutQuad)), weight: 20),
      TweenSequenceItem(tween: Tween<double>(begin: -15.0, end: 0.0).chain(CurveTween(curve: Curves.easeInQuad)), weight: 25),
    ]).animate(_controller);

    _wiggleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 0.15), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 0.15, end: -0.15), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: -0.15, end: 0.0), weight: 25),
    ]).animate(_controller);

    _controller.addListener(() {
      if (_isPlayingJoy) {
        setState(() {
          for (int i = 0; i < _sparkles.length; i++) {
            _sparkles[i] = _sparkles[i] * 1.05 + Offset(_random.nextDouble() - 0.5, _random.nextDouble() - 0.5) * 2.0;
          }
        });
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isPlayingJoy = false;
          _sparkles.clear();
        });
      }
    });
  }

  void _generateSparkles() {
    _sparkles.clear();
    for (int i = 0; i < 20; i++) {
      double angle = _random.nextDouble() * 2 * math.pi;
      double dist = 10.0 + _random.nextDouble() * 20.0;
      _sparkles.add(Offset(math.cos(angle) * dist, math.sin(angle) * dist));
    }
  }

  @override
  void didUpdateWidget(VillageAnimalsTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaced && !oldWidget.isPlaced && widget.bouncingAnimal.isNotEmpty) {
      setState(() {
        _isPlayingJoy = true;
        _generateSparkles();
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String animalEmoji = '';
    if (widget.bouncingAnimal == 'cow') animalEmoji = '🐄';
    if (widget.bouncingAnimal == 'chicken') animalEmoji = '🐔';

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade900, Colors.green.shade900],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.pets_rounded,
              size: 56,
              color: Colors.greenAccent.shade700.withValues(alpha: 0.15),
            ),
          ),
        ),

        if (_isPlayingJoy)
          ..._sparkles.map((sparkle) {
            return Positioned(
              left: 60 + sparkle.dx,
              top: 50 + sparkle.dy,
              child: Opacity(
                opacity: (1.0 - _controller.value).clamp(0.0, 1.0),
                child: Icon(Icons.star_rounded, color: Colors.yellowAccent, size: 12.0 + _random.nextInt(8)),
              ),
            );
          }),

        if (_isPlayingJoy && animalEmoji.isNotEmpty)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _bounceAnimation.value),
                child: Transform.rotate(
                  angle: _wiggleAnimation.value,
                  child: Text(
                    animalEmoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
              );
            },
          )
        else if (widget.isPlaced && animalEmoji.isNotEmpty)
          Text(
            animalEmoji,
            style: const TextStyle(fontSize: 48),
          )
        else
          const Text(
            '🐾',
            style: TextStyle(fontSize: 40, color: Colors.greenAccent),
          ),
      ],
    );
  }
}

class VillageHomeTargetWidget extends StatefulWidget {
  final bool isHovered;
  final bool isPlaced;

  const VillageHomeTargetWidget({
    super.key,
    required this.isHovered,
    required this.isPlaced,
  });

  @override
  State<VillageHomeTargetWidget> createState() => _VillageHomeTargetWidgetState();
}

class _VillageHomeTargetWidgetState extends State<VillageHomeTargetWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bucketSlideAnimation;
  late Animation<double> _bucketScaleAnimation;
  late Animation<double> _splashScaleAnimation;
  late Animation<double> _splashOpacityAnimation;
  bool _isAnimatingSplash = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

    _bucketSlideAnimation = Tween<double>(begin: -50.0, end: 20.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeInQuad)),
    );

    _bucketScaleAnimation = Tween<double>(begin: 1.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.6, curve: Curves.easeIn)),
    );

    _splashScaleAnimation = Tween<double>(begin: 0.2, end: 2.2).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.45, 0.95, curve: Curves.easeOutBack)),
    );

    _splashOpacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeOut)),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimatingSplash = false;
        });
      }
    });
  }

  @override
  void didUpdateWidget(VillageHomeTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaced && !oldWidget.isPlaced) {
      setState(() {
        _isAnimatingSplash = true;
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade900, Colors.green.shade900],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Opacity(
                opacity: (widget.isPlaced || widget.isHovered) ? 1.0 : 0.3,
                child: const Text('🛖', style: TextStyle(fontSize: 48)),
              ),
            ),
          ),
        ),

        if (_isAnimatingSplash && _controller.value < 0.6)
          Positioned(
            top: _bucketSlideAnimation.value,
            child: Transform.scale(
              scale: _bucketScaleAnimation.value,
              child: const Text('🪣', style: TextStyle(fontSize: 36)),
            ),
          ),

        if (_isAnimatingSplash && _controller.value >= 0.45)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _splashOpacityAnimation.value,
                child: Transform.scale(
                  scale: _splashScaleAnimation.value,
                  child: CustomPaint(
                    size: const Size(60, 60),
                    painter: WaterSplashPainter(progress: (_controller.value - 0.45) / 0.55),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class WaterSplashPainter extends CustomPainter {
  final double progress;

  WaterSplashPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final paint = Paint()
      ..color = Colors.lightBlueAccent.shade200.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawOval(
      Rect.fromCenter(center: center, width: 30 * progress, height: 12 * progress),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 50 * progress, height: 20 * progress),
      paint..color = Colors.blueAccent.withValues(alpha: 0.5 * (1.0 - progress)),
    );

    final dropPaint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;

    final double splashHeight = 25 * (1.0 - progress);
    canvas.drawCircle(Offset(center.dx - 8 * progress, center.dy - splashHeight * 0.8), 2.5, dropPaint);
    canvas.drawCircle(Offset(center.dx + 8 * progress, center.dy - splashHeight * 0.9), 2.0, dropPaint);
    canvas.drawCircle(Offset(center.dx - 18 * progress, center.dy - splashHeight * 0.4), 1.5, dropPaint);
    canvas.drawCircle(Offset(center.dx + 18 * progress, center.dy - splashHeight * 0.5), 1.8, dropPaint);
  }

  @override
  bool shouldRepaint(covariant WaterSplashPainter oldDelegate) => oldDelegate.progress != progress;
}

// Market Weighing Scale Widget with physical oscillation balancing physics
class MarketWeighingScaleWidget extends StatefulWidget {
  final String droppedSide; // 'left', 'right', or 'none'
  final int triggerCounter;
  const MarketWeighingScaleWidget({super.key, required this.droppedSide, required this.triggerCounter});

  @override
  State<MarketWeighingScaleWidget> createState() => _MarketWeighingScaleWidgetState();
}

class _MarketWeighingScaleWidgetState extends State<MarketWeighingScaleWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _tiltAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    // Oscillates: drops down, then bounces up/down before balancing back to 0.0
    _tiltAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: -0.7).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.7, end: 0.4).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.4, end: -0.2).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.2, end: 0.1).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.1, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(MarketWeighingScaleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCounter != oldWidget.triggerCounter) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tiltAnimation,
      builder: (context, child) {
        // Left side drops down on 'left', right side drops down on 'right'
        final double tiltFactor = widget.droppedSide == 'left' ? 0.28 : -0.28;
        final double currentAngle = _tiltAnimation.value * tiltFactor;

        return CustomPaint(
          size: const Size(140, 160),
          painter: WeighingScalePainter(tiltAngle: currentAngle),
        );
      },
    );
  }
}

// Custom painter that draws a premium brass traditional weighing scale in vector art
class WeighingScalePainter extends CustomPainter {
  final double tiltAngle; // in radians
  WeighingScalePainter({required this.tiltAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final pivotY = center.dy - 35;
    
    // Draw shadows first
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(center.dx, size.height - 5), width: 70, height: 10), shadowPaint);

    final fillPaint = Paint()
      ..color = const Color(0xFFC5A059) // Metallic bronze/gold
      ..style = PaintingStyle.fill;

    final paint = Paint()
      ..color = const Color(0xFFD4AF37) // Bright brass outline
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 1. Draw Stand base and pillar
    // Base block
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(center.dx - 28, size.height - 12, center.dx + 28, size.height - 2),
        const Radius.circular(4),
      ),
      fillPaint,
    );
    // Vertical post
    canvas.drawRect(Rect.fromLTRB(center.dx - 4, pivotY, center.dx + 4, size.height - 12), fillPaint..color = const Color(0xFFB38F4D));
    // Pivot ring
    canvas.drawCircle(Offset(center.dx, pivotY), 7, fillPaint..color = const Color(0xFFD4AF37));

    // 2. Draw Horizontal rotated beam
    final double beamLength = size.width * 0.82;
    final double halfBeam = beamLength / 2;

    // Calculate left/right tips based on rotation around pivot
    final leftTip = Offset(
      center.dx - halfBeam * math.cos(tiltAngle),
      pivotY - halfBeam * math.sin(tiltAngle),
    );
    final rightTip = Offset(
      center.dx + halfBeam * math.cos(tiltAngle),
      pivotY + halfBeam * math.sin(tiltAngle),
    );

    // Draw main beam bar
    canvas.drawLine(leftTip, rightTip, paint..strokeWidth = 5.5);
    
    // Center pointer needle (standing perpendicular to the beam, showing tilt)
    final needleTip = Offset(
      center.dx - 22 * math.sin(tiltAngle),
      pivotY - 22 * math.cos(tiltAngle),
    );
    canvas.drawLine(Offset(center.dx, pivotY), needleTip, paint..color = const Color(0xFF8B0000)..strokeWidth = 2.5);

    // 3. Draw Scale Cords and Pans
    const double cordLength = 45.0;
    const double panWidth = 38.0;

    final cordPaint = Paint()
      ..color = const Color(0xFFA1824A)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Left Pan
    final leftPanCenter = Offset(leftTip.dx, leftTip.dy + cordLength);
    // Draw 3 cords hanging down from beam tip to pan
    canvas.drawLine(leftTip, Offset(leftPanCenter.dx - panWidth / 2, leftPanCenter.dy), cordPaint);
    canvas.drawLine(leftTip, Offset(leftPanCenter.dx + panWidth / 2, leftPanCenter.dy), cordPaint);
    canvas.drawLine(leftTip, leftPanCenter, cordPaint);
    // Draw left pan bowl
    final leftPanRect = Rect.fromLTRB(leftPanCenter.dx - panWidth / 2, leftPanCenter.dy, leftPanCenter.dx + panWidth / 2, leftPanCenter.dy + 8);
    canvas.drawArc(leftPanRect, 0, math.pi, true, fillPaint..color = const Color(0xFFB8860B));
    canvas.drawArc(leftPanRect, 0, math.pi, false, paint..color = const Color(0xFFD4AF37)..strokeWidth = 2);

    // Right Pan
    final rightPanCenter = Offset(rightTip.dx, rightTip.dy + cordLength);
    // Draw 3 cords hanging down from beam tip to pan
    canvas.drawLine(rightTip, Offset(rightPanCenter.dx - panWidth / 2, rightPanCenter.dy), cordPaint);
    canvas.drawLine(rightTip, Offset(rightPanCenter.dx + panWidth / 2, rightPanCenter.dy), cordPaint);
    canvas.drawLine(rightTip, rightPanCenter, cordPaint);
    // Draw right pan bowl
    final rightPanRect = Rect.fromLTRB(rightPanCenter.dx - panWidth / 2, rightPanCenter.dy, rightPanCenter.dx + panWidth / 2, rightPanCenter.dy + 8);
    canvas.drawArc(rightPanRect, 0, math.pi, true, fillPaint..color = const Color(0xFFB8860B));
    canvas.drawArc(rightPanRect, 0, math.pi, false, paint..color = const Color(0xFFD4AF37)..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant WeighingScalePainter oldDelegate) => oldDelegate.tiltAngle != tiltAngle;
}

// Custom Wicker Basket Target Widget
class MarketBasketTargetWidget extends StatelessWidget {
  final String targetId;
  final String label;
  final bool isHovered;
  final bool isPlaced;
  final List<String> placedItems;

  const MarketBasketTargetWidget({
    super.key,
    required this.targetId,
    required this.label,
    required this.isHovered,
    required this.isPlaced,
    required this.placedItems,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, String> itemEmojis = {
      'apple': '🍎',
      'banana': '🍌',
      'mango': '🥭',
      'carrot': '🥕',
      'pumpkin': '🎃',
      'cabbage': '🥬',
    };

    return AnimatedScale(
      scale: isHovered ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isHovered ? Colors.orangeAccent : Colors.brown.shade400,
            width: isHovered ? 6 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: isHovered ? Colors.orangeAccent.withValues(alpha: 0.6) : Colors.black12,
              blurRadius: isHovered ? 20 : 8,
            )
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Beautiful wicker basket custom painter background
            Positioned.fill(
              child: CustomPaint(
                painter: WickerBasketPainter(isHovered: isHovered),
              ),
            ),
            
            // Show sorted items piled inside the wicker basket
            Positioned.fill(
              bottom: 24,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: placedItems.asMap().entries.map((entry) {
                  int idx = entry.key;
                  String itemId = entry.value;
                  String emoji = itemEmojis[itemId] ?? '🍉';
                  
                  // Position items dynamically in a natural stack inside the basket
                  double xOffset = (idx % 3 - 1) * 20.0 + (idx >= 3 ? 8.0 : 0.0);
                  double yOffset = -12.0 - (idx ~/ 3) * 16.0;
                  
                  return Transform.translate(
                    offset: Offset(xOffset, yOffset),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Plaque text label at the bottom of the wicker basket
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.brown.shade800.withValues(alpha: 0.95),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter to draw Sri Lankan woven wicker baskets (වේවැල් වට්ටි/කූඩ)
class WickerBasketPainter extends CustomPainter {
  final bool isHovered;
  WickerBasketPainter({required this.isHovered});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final fillPaint = Paint()
      ..color = Colors.orange.shade50.withValues(alpha: 0.9) // interior base
      ..style = PaintingStyle.fill;
    
    // Draw rounded background
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(20)), fillPaint);

    final basketPaint = Paint()
      ..color = isHovered ? Colors.orange.shade700 : Colors.brown.shade600
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final weavePaint = Paint()
      ..color = isHovered ? Colors.orange.shade900.withValues(alpha: 0.3) : Colors.brown.shade800.withValues(alpha: 0.35)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw the wicker basket shape (curved semi-trapezoid body)
    final path = Path();
    final startY = size.height * 0.42;
    final endY = size.height - 10;
    
    path.moveTo(10, startY);
    path.quadraticBezierTo(size.width / 2, startY - 12, size.width - 10, startY);
    path.lineTo(size.width - 22, endY);
    path.quadraticBezierTo(size.width / 2, endY + 8, 22, endY);
    path.close();

    // Fill basket interior with warm straw base color
    canvas.drawPath(path, Paint()..color = Colors.amber.shade100..style = PaintingStyle.fill);

    // Draw grid of weave lines (horizontal and vertical curves)
    // Horizontal curves
    for (double i = 0.5; i < 0.95; i += 0.12) {
      final y = size.height * i;
      final hPath = Path();
      hPath.moveTo(22, y);
      hPath.quadraticBezierTo(size.width / 2, y + 6, size.width - 22, y);
      canvas.drawPath(hPath, weavePaint);
    }
    // Vertical struts
    for (double i = 0.25; i <= 0.75; i += 0.125) {
      final xTop = size.width * i;
      final xBottom = 22 + (xTop - 22) * 0.75; // slightly tapered
      canvas.drawLine(Offset(xTop, startY), Offset(xBottom, endY), weavePaint);
    }

    // Draw the main basket outline
    canvas.drawPath(path, basketPaint);

    // Rim loop braid details (overlapping circles or ellipses at the top rim)
    final rimPaint = Paint()
      ..color = isHovered ? Colors.orange.shade800 : Colors.brown.shade700
      ..style = PaintingStyle.fill;

    for (double x = 12; x < size.width - 12; x += 14) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, startY), width: 16, height: 9),
        rimPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WickerBasketPainter oldDelegate) => oldDelegate.isHovered != isHovered;
}
